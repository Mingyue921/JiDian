function clamp(value, min, max, fallback) {
  const number = Number(value);
  if (!Number.isFinite(number)) {
    return fallback;
  }
  return Math.min(max, Math.max(min, number));
}

function asDateText(value, fallback) {
  const text = String(value || '').slice(0, 10);
  return /^\d{4}-\d{2}-\d{2}$/.test(text) ? text : fallback;
}

function toDate(value) {
  if (!value) {
    return null;
  }
  const date = new Date(String(value).includes('T') ? value : String(value).replace(' ', 'T'));
  return Number.isNaN(date.getTime()) ? null : date;
}

function formatDateTime(date) {
  const pad = value => String(value).padStart(2, '0');
  return `${date.getFullYear()}-${pad(date.getMonth() + 1)}-${pad(date.getDate())} ${pad(date.getHours())}:${pad(date.getMinutes())}:${pad(date.getSeconds())}`;
}

function addMinutes(date, minutes) {
  return new Date(date.getTime() + Number(minutes) * 60000);
}

function overlap(aStart, aEnd, bStart, bEnd) {
  return aStart < bEnd && bStart < aEnd;
}

function normalizeEnum(value, allowed, fallback) {
  const text = String(value || '').toLowerCase();
  return allowed.includes(text) ? text : fallback;
}

function buildDagMeta(items) {
  const byId = new Map(items.map(item => [item.id, item]));
  const critical = new Set();
  items.forEach(item => {
    (item.depends_on || []).forEach(dep => {
      if (byId.has(dep)) {
        critical.add(dep);
        critical.add(item.id);
      }
    });
  });
  return items.map(item => ({
    ...item,
    critical_path: critical.has(item.id) || item.risk_level === 'high'
  }));
}

function normalizeSubtasks(payload, fallback, context = {}) {
  const items = Array.isArray(payload?.subtasks) ? payload.subtasks : [];
  const finalDeadline = asDateText(context.finalDeadline, '9999-12-31');
  const ids = new Set();
  const normalized = items
    .map((item, index) => {
      const id = String(item.id || `task_${index + 1}`).trim().replace(/\s+/g, '_');
      const due = asDateText(item.due_date || item.deadline, '');
      const safeDue = due && due <= finalDeadline ? due : finalDeadline;
      const dependsOn = Array.isArray(item.depends_on) ? item.depends_on.map(String).filter(dep => ids.has(dep)) : [];
      ids.add(id);
      return {
        id,
        title: String(item.title || '').trim().slice(0, 80),
        due_date: safeDue,
        estimated_duration: clamp(item.estimated_duration || item.estimatedMinutes, 30, 360, 60),
        priority: normalizeEnum(item.priority, ['high', 'medium', 'low'], index < 2 ? 'high' : 'medium'),
        depends_on: dependsOn,
        splittable: item.splittable !== false,
        checkpoint: Boolean(item.checkpoint),
        risk_level: normalizeEnum(item.risk_level, ['high', 'medium', 'low'], safeDue === finalDeadline ? 'high' : 'medium'),
        completed: false,
        reason: String(item.reason || '').trim() || 'Planned from goal deadline, available time, and task dependencies.'
      };
    })
    .filter(item => item.title && item.due_date);

  if (normalized.length === 0) {
    return fallback;
  }
  if (!normalized.some(item => item.checkpoint)) {
    normalized[normalized.length - 1].checkpoint = true;
    normalized[normalized.length - 1].title = normalized[normalized.length - 1].title.includes('Review')
      ? normalized[normalized.length - 1].title
      : `${normalized[normalized.length - 1].title} Review`;
  }
  return buildDagMeta(normalized);
}

function isInsideAnySlot(start, end, freeSlots) {
  return freeSlots.some(slot => {
    const slotStart = toDate(slot.start);
    const slotEnd = toDate(slot.end);
    return slotStart && slotEnd && start >= slotStart && end <= slotEnd;
  });
}

function normalizeRecommendations(payload, fallback, context = {}) {
  const items = Array.isArray(payload?.recommendations) ? payload.recommendations : [];
  const freeSlots = Array.isArray(context.freeSlots) ? context.freeSlots : [];
  const normalized = items
    .map(item => {
      const start = toDate(item.start_time || item.startTime);
      const end = toDate(item.end_time || item.endTime);
      return {
        subtask_id: Number(item.subtask_id || item.subtaskId || item.id),
        title: String(item.title || '').trim().slice(0, 80),
        start_time: start ? formatDateTime(start) : '',
        end_time: end ? formatDateTime(end) : '',
        reason: String(item.reason || '').trim() || 'Recommended by AI based on deadline and free time.',
        priority_score: clamp(item.priority_score, 0, 100, 60),
        energy_match: normalizeEnum(item.energy_match, ['deep', 'light', 'review'], 'review'),
        risk_level: normalizeEnum(item.risk_level, ['high', 'medium', 'low'], 'medium')
      };
    })
    .filter(item => {
      const start = toDate(item.start_time);
      const end = toDate(item.end_time);
      return item.subtask_id && item.title && start && end && start < end && (freeSlots.length === 0 || isInsideAnySlot(start, end, freeSlots));
    });
  return normalized.length > 0 ? normalized : fallback;
}

function findConflicts(startTime, endTime, existingEvents) {
  const start = toDate(startTime);
  const end = toDate(endTime);
  if (!start || !end) {
    return [];
  }
  return (existingEvents || [])
    .filter(event => {
      const busyStart = toDate(event.start_time || event.startTime);
      const busyEnd = toDate(event.end_time || event.endTime);
      return busyStart && busyEnd && overlap(start, end, busyStart, busyEnd);
    })
    .map(event => ({
      id: event.id,
      title: event.title,
      start_time: event.start_time || event.startTime,
      end_time: event.end_time || event.endTime
    }));
}

function normalizeIntake(payload, fallbackValue, body, nextIntakeId, context = {}) {
  const title = String(payload?.title || '').trim().slice(0, 80);
  const startTime = String(payload?.start_time || payload?.startTime || '');
  const endTime = String(payload?.end_time || payload?.endTime || '');
  const start = toDate(startTime);
  const end = toDate(endTime);
  if (!title || !start || !end || start >= end) {
    return fallbackValue();
  }
  const uncertain = Array.isArray(payload.uncertain_fields) ? payload.uncertain_fields.map(String) : [];
  const conflicts = findConflicts(startTime, endTime, context.existingEvents || []);
  const confidence = clamp(payload.confidence, 0, 1, 0.82);
  return {
    intake_id: nextIntakeId(),
    source: body.source || 'text_share',
    title,
    start_time: formatDateTime(start),
    end_time: formatDateTime(end),
    location: String(payload.location || '').slice(0, 80),
    confidence,
    uncertain_fields: uncertain,
    need_user_confirm: Boolean(payload.need_user_confirm) || confidence < 0.8 || uncertain.length > 0 || conflicts.length > 0,
    conflicts,
    reason: String(payload.reason || '').trim(),
    raw_text: String(body.text || body.raw_text || body.image_ocr_text || '')
  };
}

function normalizeReschedule(payload, fallback, context = {}) {
  const items = Array.isArray(payload?.adjustments) ? payload.adjustments : [];
  const freeSlots = Array.isArray(context.freeSlots) ? context.freeSlots : [];
  const normalized = items
    .map(item => {
      const start = toDate(item.recommended_start_time || item.start_time);
      const end = toDate(item.recommended_end_time || item.end_time);
      return {
        subtask_id: Number(item.subtask_id || item.subtaskId || item.id),
        title: String(item.title || '').trim().slice(0, 80),
        action: normalizeEnum(item.action, ['keep', 'delay', 'advance', 'split', 'merge', 'drop'], 'keep'),
        new_due_date: asDateText(item.new_due_date || item.due_date, ''),
        recommended_start_time: start ? formatDateTime(start) : '',
        recommended_end_time: end ? formatDateTime(end) : '',
        reason: String(item.reason || '').trim() || 'Adjusted from progress, DDL risk, and available free slots.',
        risk_level: normalizeEnum(item.risk_level, ['high', 'medium', 'low'], 'medium')
      };
    })
    .filter(item => {
      if (!item.subtask_id || !item.title) {
        return false;
      }
      if (!item.recommended_start_time || !item.recommended_end_time || freeSlots.length === 0) {
        return true;
      }
      return isInsideAnySlot(toDate(item.recommended_start_time), toDate(item.recommended_end_time), freeSlots);
    });
  if (normalized.length === 0) {
    return fallback;
  }
  return {
    adjustments: normalized,
    warnings: Array.isArray(payload.warnings) ? payload.warnings.map(item => ({
      level: normalizeEnum(item.level, ['high', 'medium', 'low'], 'medium'),
      message: String(item.message || '').trim()
    })).filter(item => item.message) : [],
    summary: String(payload.summary || 'Schedule adjusted from current progress.').trim()
  };
}

module.exports = {
  addMinutes,
  asDateText,
  findConflicts,
  formatDateTime,
  normalizeIntake,
  normalizeRecommendations,
  normalizeReschedule,
  normalizeSubtasks,
  toDate
};
