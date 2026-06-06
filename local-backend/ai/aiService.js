const { ModelClient } = require('./modelClient');
const { decomposePrompt, intakePrompt, recommendPrompt, reschedulePrompt } = require('./prompts');
const { sanitizeForModel } = require('./privacySanitizer');
const {
  normalizeIntake,
  normalizeRecommendations,
  normalizeReschedule,
  normalizeSubtasks
} = require('./validators');

function createAiService(deps) {
  const client = new ModelClient(process.env);

  async function withFallback(label, modelCall, fallbackValue) {
    try {
      return {
        data: await modelCall(),
        meta: { provider: client.enabled ? 'model' : 'mock', fallback: false }
      };
    } catch (error) {
      console.warn(`[ai] ${label} fallback: ${error.message}`);
      return {
        data: fallbackValue(),
        meta: { provider: 'mock', fallback: true, reason: error.message }
      };
    }
  }

  return {
    async decomposeLongEvent(body) {
      return withFallback('decompose', async () => {
        const sanitized = sanitizeForModel(body);
        const payload = await client.chatJson(decomposePrompt(sanitized.data));
        const fallback = deps.decomposeLongEvent(body);
        return normalizeSubtasks(payload, fallback, {
          finalDeadline: body.deadline || body.final_ddl,
          privacy: sanitized.meta
        });
      }, () => deps.decomposeLongEvent(body));
    },

    async recommendSlots(userId, date, candidates) {
      return withFallback('recommend-slots', async () => {
        const pending = (candidates && candidates.length ? candidates : deps.subTasks)
          .filter(item => !item.completed)
          .sort((a, b) => String(a.due_date).localeCompare(String(b.due_date)));
        const input = {
          user_id: userId,
          date,
          free_slots: deps.getFreeSlotsForDate(userId, date),
          pending_subtasks: pending
        };
        const sanitized = sanitizeForModel(input);
        const payload = await client.chatJson(recommendPrompt(sanitized.data));
        const fallback = deps.recommendSlots(userId, date, candidates);
        return normalizeRecommendations(payload, fallback, {
          freeSlots: input.free_slots,
          privacy: sanitized.meta
        });
      }, () => deps.recommendSlots(userId, date, candidates));
    },

    async parseSchedule(body) {
      return withFallback('intake-parse', async () => {
        const sanitized = sanitizeForModel(body);
        const payload = await client.chatJson(intakePrompt(sanitized.data));
        const fallbackValue = () => deps.parseScheduleText(body.text || body.raw_text || body.image_ocr_text, body.source);
        return normalizeIntake(payload, fallbackValue, body, deps.nextIntakeId, {
          existingEvents: body.existing_events || [],
          privacy: sanitized.meta
        });
      }, () => deps.parseScheduleText(body.text || body.raw_text || body.image_ocr_text, body.source));
    },

    async reschedule(body) {
      return withFallback('reschedule', async () => {
        const userId = Number(body.user_id || body.userId || 1);
        const date = String(body.date || body.reference_date || '');
        const freeSlots = Array.isArray(body.free_slots) ? body.free_slots : (date ? deps.getFreeSlotsForDate(userId, date) : []);
        const input = {
          user_id: userId,
          date,
          goal: body.goal || body.long_event || null,
          final_deadline: body.final_ddl || body.deadline || body.goal?.final_ddl,
          subtasks: body.subtasks || [],
          events: body.events || [],
          free_slots: freeSlots,
          daily_available_minutes: body.dailyAvailableMinutes || body.daily_available_minutes || 120
        };
        const sanitized = sanitizeForModel(input);
        const payload = await client.chatJson(reschedulePrompt(sanitized.data));
        const fallback = deps.reschedule(body, freeSlots);
        return normalizeReschedule(payload, fallback, {
          freeSlots,
          privacy: sanitized.meta
        });
      }, () => {
        const userId = Number(body.user_id || body.userId || 1);
        const date = String(body.date || body.reference_date || '');
        const freeSlots = Array.isArray(body.free_slots) ? body.free_slots : (date ? deps.getFreeSlotsForDate(userId, date) : []);
        return deps.reschedule(body, freeSlots);
      });
    },

    status() {
      return {
        enabled: client.enabled,
        provider: client.enabled ? 'openai-compatible' : 'mock',
        model: client.enabled ? client.model : 'local-rules'
      };
    }
  };
}

module.exports = {
  createAiService
};
