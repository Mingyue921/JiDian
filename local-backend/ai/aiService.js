const { ModelClient } = require('./modelClient');
const { decomposePrompt, intakePrompt, recommendPrompt } = require('./prompts');

function asDateText(value, fallback) {
  const text = String(value || '').slice(0, 10);
  return /^\d{4}-\d{2}-\d{2}$/.test(text) ? text : fallback;
}

function normalizeSubtasks(payload, fallback) {
  const items = Array.isArray(payload?.subtasks) ? payload.subtasks : [];
  const normalized = items
    .map(item => ({
      title: String(item.title || '').trim(),
      due_date: asDateText(item.due_date || item.deadline, ''),
      estimated_duration: Math.min(360, Math.max(30, Number(item.estimated_duration || item.estimatedMinutes || 60))),
      completed: false,
      reason: String(item.reason || '').trim()
    }))
    .filter(item => item.title && item.due_date);
  return normalized.length > 0 ? normalized : fallback;
}

function normalizeRecommendations(payload, fallback) {
  const items = Array.isArray(payload?.recommendations) ? payload.recommendations : [];
  const normalized = items
    .map(item => ({
      subtask_id: Number(item.subtask_id || item.subtaskId || item.id),
      title: String(item.title || '').trim(),
      start_time: String(item.start_time || item.startTime || ''),
      end_time: String(item.end_time || item.endTime || ''),
      reason: String(item.reason || '').trim() || 'Recommended by AI based on deadline and free time.'
    }))
    .filter(item => item.subtask_id && item.title && item.start_time && item.end_time);
  return normalized.length > 0 ? normalized : fallback;
}

function normalizeIntake(payload, fallbackValue, body, nextIntakeId) {
  const title = String(payload?.title || '').trim();
  const startTime = String(payload?.start_time || payload?.startTime || '');
  const endTime = String(payload?.end_time || payload?.endTime || '');
  if (!title || !startTime || !endTime) {
    return fallbackValue();
  }
  return {
    intake_id: nextIntakeId(),
    source: body.source || 'text_share',
    title,
    start_time: startTime,
    end_time: endTime,
    location: String(payload.location || ''),
    confidence: Math.max(0, Math.min(1, Number(payload.confidence || 0.82))),
    raw_text: String(body.text || body.raw_text || body.image_ocr_text || '')
  };
}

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
        const payload = await client.chatJson(decomposePrompt(body));
        const fallback = deps.decomposeLongEvent(body);
        return normalizeSubtasks(payload, fallback);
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
        const payload = await client.chatJson(recommendPrompt(input));
        const fallback = deps.recommendSlots(userId, date, candidates);
        return normalizeRecommendations(payload, fallback);
      }, () => deps.recommendSlots(userId, date, candidates));
    },

    async parseSchedule(body) {
      return withFallback('intake-parse', async () => {
        const payload = await client.chatJson(intakePrompt(body));
        const fallbackValue = () => deps.parseScheduleText(body.text || body.raw_text || body.image_ocr_text, body.source);
        return normalizeIntake(payload, fallbackValue, body, deps.nextIntakeId);
      }, () => deps.parseScheduleText(body.text || body.raw_text || body.image_ocr_text, body.source));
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
