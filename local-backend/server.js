const http = require('http');
const os = require('os');
const fs = require('fs');
const path = require('path');
const { URL } = require('url');
const { createAiService } = require('./ai/aiService');

const PORT = Number(process.env.PORT || 3000);
const DATA_FILE = process.env.DATA_FILE || path.join(__dirname, 'data.json');

let nextEventId = 9;
let nextLongEventId = 2;
let nextSubTaskId = 8;
let nextIntakeId = 1;
let nextUserId = 2;
let nextReminderId = 1;

const users = [
  {
    id: 1,
    phone: '13800000000',
    password: '123456',
    nickname: 'Demo User'
  }
];

const reminders = [];
const deviceTokens = [];

const events = [
  {
    id: 1,
    user_id: 1,
    title: 'Finish JiDian home calendar demo',
    start_time: '2026-06-01 20:00:00',
    end_time: '2026-06-01 21:30:00',
    type: 'subtask',
    related_long_event_id: 1,
    related_subtask_id: 3,
    source: 'ai_plan'
    ,
    timezone: 'Asia/Shanghai',
    reminder_minutes: [10],
    rrule: '',
    sync_status: 'synced',
    system_calendar_event_id: ''
  },
  {
    id: 2,
    user_id: 1,
    title: 'Team daily sync',
    start_time: '2026-06-01 22:00:00',
    end_time: '2026-06-01 22:10:00',
    type: 'normal',
    source: 'manual'
    ,
    timezone: 'Asia/Shanghai',
    reminder_minutes: [10],
    rrule: '',
    sync_status: 'synced',
    system_calendar_event_id: ''
  },
  {
    id: 3,
    user_id: 1,
    title: 'Align backend calendar and AI APIs',
    start_time: '2026-06-03 19:30:00',
    end_time: '2026-06-03 22:30:00',
    type: 'subtask',
    related_long_event_id: 1,
    related_subtask_id: 5,
    source: 'ai_plan'
    ,
    timezone: 'Asia/Shanghai',
    reminder_minutes: [10],
    rrule: '',
    sync_status: 'pending',
    system_calendar_event_id: ''
  }
];

const longTermEvents = [
  {
    id: 1,
    user_id: 1,
    title: 'A3 JiDian preliminary submission',
    description: 'AI-aware schedule and long-term goal management platform. Submit demo app, text description, PPT, source code, data, system design summary and detailed design document.',
    final_ddl: '2026-06-07',
    event_kind: 'long_term',
    status: 'active',
    created_at: '2026-05-23 20:00:00'
  }
];

const subTasks = [
  {
    id: 1,
    long_term_event_id: 1,
    title: 'Finish home calendar and today recommendation demo',
    due_date: '2026-05-25',
    estimated_duration: 180,
    completed: true,
    recommended_start_time: '2026-06-01 20:00:00',
    recommended_end_time: '2026-06-01 21:30:00',
    source: 'ai'
  },
  {
    id: 2,
    long_term_event_id: 1,
    title: 'Create long-term goal and material input flow',
    due_date: '2026-05-27',
    estimated_duration: 150,
    completed: true,
    source: 'ai'
  },
  {
    id: 3,
    long_term_event_id: 1,
    title: 'Finish AI decomposition confirmation page',
    due_date: '2026-05-29',
    estimated_duration: 120,
    completed: false,
    recommended_start_time: '2026-06-01 20:00:00',
    recommended_end_time: '2026-06-01 21:30:00',
    source: 'ai'
  },
  {
    id: 4,
    long_term_event_id: 1,
    title: 'Finish dashboard, progress timeline and DDL warning',
    due_date: '2026-05-31',
    estimated_duration: 180,
    completed: false,
    source: 'ai'
  },
  {
    id: 5,
    long_term_event_id: 1,
    title: 'Connect backend calendar, task and AI APIs',
    due_date: '2026-06-03',
    estimated_duration: 240,
    completed: false,
    recommended_start_time: '2026-06-03 19:30:00',
    recommended_end_time: '2026-06-03 22:30:00',
    source: 'ai'
  },
  {
    id: 6,
    long_term_event_id: 1,
    title: 'Create demo PPT and written explanation',
    due_date: '2026-06-05',
    estimated_duration: 180,
    completed: false,
    source: 'ai'
  },
  {
    id: 7,
    long_term_event_id: 1,
    title: 'Package source code, data and system design docs',
    due_date: '2026-06-06',
    estimated_duration: 180,
    completed: false,
    source: 'ai'
  }
];

const intakeRecords = [];

function replaceArray(target, source) {
  target.splice(0, target.length);
  source.forEach(item => target.push(item));
}

function loadState() {
  if (!fs.existsSync(DATA_FILE)) {
    return;
  }
  try {
    const state = JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
    if (Array.isArray(state.events)) {
      replaceArray(events, state.events);
    }
    if (Array.isArray(state.longTermEvents)) {
      replaceArray(longTermEvents, state.longTermEvents);
    }
    if (Array.isArray(state.subTasks)) {
      replaceArray(subTasks, state.subTasks);
    }
    if (Array.isArray(state.intakeRecords)) {
      replaceArray(intakeRecords, state.intakeRecords);
    }
    if (Array.isArray(state.users)) {
      replaceArray(users, state.users);
    }
    if (Array.isArray(state.reminders)) {
      replaceArray(reminders, state.reminders);
    }
    if (Array.isArray(state.deviceTokens)) {
      replaceArray(deviceTokens, state.deviceTokens);
    }
    nextEventId = Number(state.nextEventId || nextEventId);
    nextLongEventId = Number(state.nextLongEventId || nextLongEventId);
    nextSubTaskId = Number(state.nextSubTaskId || nextSubTaskId);
    nextIntakeId = Number(state.nextIntakeId || nextIntakeId);
    nextUserId = Number(state.nextUserId || nextUserId);
    nextReminderId = Number(state.nextReminderId || nextReminderId);
  } catch (error) {
    console.warn(`Failed to load local backend state: ${error.message}`);
  }
}

function saveState() {
  const state = {
    nextEventId,
    nextLongEventId,
    nextSubTaskId,
    nextIntakeId,
    nextUserId,
    nextReminderId,
    users,
    reminders,
    deviceTokens,
    events,
    longTermEvents,
    subTasks,
    intakeRecords
  };
  fs.writeFileSync(DATA_FILE, JSON.stringify(state, null, 2), 'utf8');
}

function sendJson(res, statusCode, payload) {
  const body = JSON.stringify(payload);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET,POST,PATCH,DELETE,OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type'
  });
  res.end(body);
}

function sendOk(res, data, message = 'ok') {
  sendJson(res, 200, { code: 0, message, data });
}

function publicUser(user) {
  return {
    id: user.id,
    nickname: user.nickname,
    phone: user.phone
  };
}

function createToken(user) {
  return Buffer.from(`${user.id}:${user.phone}:${Date.now()}`).toString('base64url');
}

function readJson(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', chunk => {
      raw += chunk.toString();
    });
    req.on('end', () => {
      if (!raw) {
        resolve({});
        return;
      }
      try {
        resolve(JSON.parse(raw));
      } catch (error) {
        reject(error);
      }
    });
  });
}

function pad2(value) {
  return String(value).padStart(2, '0');
}

function toDate(value) {
  if (!value) {
    return null;
  }
  if (value instanceof Date) {
    return value;
  }
  const text = String(value).trim();
  const normal = text.includes('T') ? text : text.replace(' ', 'T');
  const parsed = new Date(normal);
  if (!Number.isNaN(parsed.getTime())) {
    return parsed;
  }
  const match = text.match(/^(\d{4})-?(\d{2})-?(\d{2})(?:T?(\d{2})(\d{2})(\d{2})?)?/);
  if (!match) {
    return null;
  }
  return new Date(
    Number(match[1]),
    Number(match[2]) - 1,
    Number(match[3]),
    Number(match[4] || 0),
    Number(match[5] || 0),
    Number(match[6] || 0)
  );
}

function formatDateTime(date) {
  return `${date.getFullYear()}-${pad2(date.getMonth() + 1)}-${pad2(date.getDate())} ${pad2(date.getHours())}:${pad2(date.getMinutes())}:${pad2(date.getSeconds())}`;
}

function datePart(value) {
  return String(value || '').slice(0, 10);
}

function minutesBetween(start, end) {
  return Math.max(0, Math.round((end.getTime() - start.getTime()) / 60000));
}

function addMinutes(date, minutes) {
  return new Date(date.getTime() + minutes * 60000);
}

function overlap(aStart, aEnd, bStart, bEnd) {
  return aStart < bEnd && bStart < aEnd;
}

function getSubtasksForLongEvent(longEventId) {
  return subTasks.filter(item => item.long_term_event_id === Number(longEventId));
}

function serializeSubTask(item) {
  return {
    id: item.id,
    long_term_event_id: item.long_term_event_id,
    title: item.title,
    due_date: item.due_date,
    estimated_duration: item.estimated_duration,
    is_completed: item.completed ? 1 : 0,
    completed_at: item.completed ? (item.completed_at || null) : null,
    recommended_start_time: item.recommended_start_time,
    recommended_end_time: item.recommended_end_time,
    completed: item.completed
  };
}

function progressOf(longEventId) {
  const items = getSubtasksForLongEvent(longEventId);
  if (items.length === 0) {
    return 0;
  }
  const completed = items.filter(item => item.completed).length;
  return Math.round((completed * 100) / items.length);
}

function enrichLongEvent(item) {
  const items = getSubtasksForLongEvent(item.id);
  const completed = items.filter(task => task.completed).length;
  return {
    id: item.id,
    user_id: item.user_id,
    title: item.title,
    description: item.description,
    final_ddl: item.final_ddl,
    status: item.status,
    progress: progressOf(item.id),
    subtask_count: items.length,
    completed_count: completed,
    totalSubtasks: items.length,
    completedSubtasks: String(completed)
  };
}

function getFreeSlotsForDate(userId, date) {
  const workingSlots = [
    [new Date(`${date}T08:00:00`), new Date(`${date}T12:00:00`)],
    [new Date(`${date}T14:00:00`), new Date(`${date}T18:00:00`)],
    [new Date(`${date}T19:00:00`), new Date(`${date}T22:30:00`)]
  ];
  const busy = events
    .filter(item => item.user_id === Number(userId) && datePart(item.start_time) === date)
    .map(item => [toDate(item.start_time), toDate(item.end_time)])
    .filter(pair => pair[0] && pair[1])
    .sort((a, b) => a[0].getTime() - b[0].getTime());

  const free = [];
  workingSlots.forEach(slot => {
    let cursor = slot[0];
    busy.forEach(item => {
      if (!overlap(slot[0], slot[1], item[0], item[1])) {
        return;
      }
      if (cursor < item[0] && minutesBetween(cursor, item[0]) >= 20) {
        free.push({ start: formatDateTime(cursor), end: formatDateTime(item[0]), minutes: minutesBetween(cursor, item[0]) });
      }
      if (cursor < item[1]) {
        cursor = item[1];
      }
    });
    if (cursor < slot[1] && minutesBetween(cursor, slot[1]) >= 20) {
      free.push({ start: formatDateTime(cursor), end: formatDateTime(slot[1]), minutes: minutesBetween(cursor, slot[1]) });
    }
  });
  return free;
}

function decomposeLongEvent(body) {
  const title = String(body.title || 'Long-term goal');
  const deadlineText = String(body.deadline || body.final_ddl || '').slice(0, 10) || '2026-06-07';
  const deadline = toDate(`${deadlineText} 23:59:00`) || new Date('2026-06-07T23:59:00');
  const dailyMinutes = Number(body.dailyAvailableMinutes || body.daily_available_minutes || 120);
  const materialText = String(body.materialText || body.description || '');
  const hasCourse = /course|class|syllabus|课程|大纲/i.test(materialText);
  const hasContest = /ppt|source|code|design|submit|提交|源码|答辩|演示/i.test(materialText + title);
  const baseNames = hasContest ? [
    'Extract submission requirements and checklist',
    'Build core app interaction demo',
    'Connect backend calendar and task APIs',
    'Prepare data, source package and design documents',
    'Create PPT and rehearse final demo'
  ] : hasCourse ? [
    'Read syllabus and split knowledge modules',
    'Arrange first review round',
    'Complete exercises and weak-point notes',
    'Run mock review and adjust plan',
    'Final summary before deadline'
  ] : [
    'Clarify scope and success criteria',
    'Split work into executable milestones',
    'Finish core implementation',
    'Review and polish deliverables',
    'Buffer for final risk handling'
  ];

  const totalDays = Math.max(1, Math.ceil((deadline.getTime() - Date.now()) / 86400000));
  const stepDays = Math.max(1, Math.floor(totalDays / baseNames.length));
  return baseNames.map((name, index) => {
    const due = new Date(deadline.getTime());
    due.setDate(deadline.getDate() - Math.max(0, (baseNames.length - 1 - index) * stepDays));
    const id = `task_${index + 1}`;
    return {
      id,
      title: `${name}: ${title}`,
      due_date: `${due.getFullYear()}-${pad2(due.getMonth() + 1)}-${pad2(due.getDate())}`,
      estimated_duration: Math.min(240, Math.max(45, Math.round(dailyMinutes * (index === 2 ? 1.5 : 1)))),
      priority: index <= 1 || index === baseNames.length - 1 ? 'high' : 'medium',
      depends_on: index === 0 ? [] : [`task_${index}`],
      splittable: index !== baseNames.length - 1,
      checkpoint: index === baseNames.length - 1 || /review|final|summary|rehearse/i.test(name),
      risk_level: index >= baseNames.length - 2 ? 'high' : 'medium',
      critical_path: true,
      completed: false,
      reason: index === 0 ? 'Start from requirement clarification to reduce planning risk.' : 'Scheduled before the final DDL with buffer.'
    };
  });
}

function parseScheduleText(text, source) {
  const raw = String(text || '');
  const dateMatch = raw.match(/(20\d{2})[-/.年](\d{1,2})[-/.月](\d{1,2})/);
  const timeMatch = raw.match(/(\d{1,2})[:：](\d{2})(?:\s*[-~至到]\s*(\d{1,2})[:：](\d{2}))?/);
  const title = raw
    .replace(/\s+/g, ' ')
    .slice(0, 48)
    .trim() || 'Imported schedule';
  const year = dateMatch ? Number(dateMatch[1]) : 2026;
  const month = dateMatch ? Number(dateMatch[2]) : 6;
  const day = dateMatch ? Number(dateMatch[3]) : 1;
  const startHour = timeMatch ? Number(timeMatch[1]) : 9;
  const startMinute = timeMatch ? Number(timeMatch[2]) : 0;
  const endHour = timeMatch && timeMatch[3] ? Number(timeMatch[3]) : startHour + 1;
  const endMinute = timeMatch && timeMatch[4] ? Number(timeMatch[4]) : startMinute;
  const start = new Date(year, month - 1, day, startHour, startMinute, 0);
  const end = new Date(year, month - 1, day, endHour, endMinute, 0);
  return {
    intake_id: nextIntakeId++,
    source: source || 'text_share',
    title,
    start_time: formatDateTime(start),
    end_time: formatDateTime(end),
    location: raw.match(/(?:地点|location)[:： ]([^,，。]+)/i)?.[1] || '',
    confidence: dateMatch && timeMatch ? 0.92 : 0.62,
    raw_text: raw
  };
}

function parseScheduleTextEnhanced(text, source) {
  const raw = String(text || '');
  const now = new Date();
  const dateMatch = raw.match(/(20\d{2})[-/.年](\d{1,2})[-/.月](\d{1,2})/);
  const monthDayMatch = raw.match(/(?<!\d)(\d{1,2})[-/.月](\d{1,2})(?:日|号)?/);
  const weekMatch = raw.match(/(?:下周|下星期|下礼拜|本周|这周|周|星期|礼拜)([一二三四五六日天1-7])/);
  const relativeMatch = raw.match(/(今天|今晚|明天|明晚|后天|大后天|DDL前一天|ddl前一天)/i);
  const timeMatch = raw.match(/(?<!\d)(\d{1,2})(?:[:：点时](\d{2})?)?(?!\d)(?:\s*[-~至到]\s*(\d{1,2})(?:[:：点时](\d{2})?)?(?!\d))?/);
  const period = raw.match(/(上午|中午|下午|晚上|晚间|今晚|明晚)/)?.[1] || '';
  const title = raw.replace(/\s+/g, ' ').slice(0, 48).trim() || 'Imported schedule';
  let date = new Date(now.getFullYear(), now.getMonth(), now.getDate(), 0, 0, 0);
  if (dateMatch) {
    date = new Date(Number(dateMatch[1]), Number(dateMatch[2]) - 1, Number(dateMatch[3]), 0, 0, 0);
  } else if (relativeMatch) {
    const textValue = relativeMatch[1].toLowerCase();
    const offset = textValue.includes('大后天') ? 3 : textValue.includes('后天') ? 2 : textValue.includes('明') ? 1 : textValue.includes('ddl') ? 6 : 0;
    date.setDate(date.getDate() + offset);
  } else if (weekMatch) {
    const weekMap = { '一': 1, '二': 2, '三': 3, '四': 4, '五': 5, '六': 6, '日': 0, '天': 0, '1': 1, '2': 2, '3': 3, '4': 4, '5': 5, '6': 6, '7': 0 };
    const target = weekMap[weekMatch[1]];
    const current = date.getDay();
    let offset = (target - current + 7) % 7;
    if (raw.includes('下周') || raw.includes('下星期') || raw.includes('下礼拜') || offset === 0) {
      offset += 7;
    }
    date.setDate(date.getDate() + offset);
  } else if (monthDayMatch) {
    date = new Date(now.getFullYear(), Number(monthDayMatch[1]) - 1, Number(monthDayMatch[2]), 0, 0, 0);
  } else {
    date = new Date(2026, 5, 4, 0, 0, 0);
  }
  let startHour = timeMatch ? Number(timeMatch[1]) : 9;
  const startMinute = timeMatch && timeMatch[2] ? Number(timeMatch[2]) : 0;
  if ((period.includes('下午') || period.includes('晚上') || period.includes('晚间')) && startHour < 12) {
    startHour += 12;
  }
  if (period.includes('中午') && startHour < 11) {
    startHour = 12;
  }
  let endHour = timeMatch && timeMatch[3] ? Number(timeMatch[3]) : startHour + 1;
  const endMinute = timeMatch && timeMatch[4] ? Number(timeMatch[4]) : startMinute;
  if ((period.includes('下午') || period.includes('晚上') || period.includes('晚间')) && endHour < 12) {
    endHour += 12;
  }
  const start = new Date(date.getFullYear(), date.getMonth(), date.getDate(), startHour, startMinute, 0);
  const end = new Date(date.getFullYear(), date.getMonth(), date.getDate(), endHour, endMinute, 0);
  const uncertain = [];
  if (!dateMatch && !relativeMatch && !weekMatch && !monthDayMatch) {
    uncertain.push('date');
  }
  if (!timeMatch) {
    uncertain.push('time');
  }
  return {
    intake_id: nextIntakeId++,
    source: source || 'text_share',
    title,
    start_time: formatDateTime(start),
    end_time: formatDateTime(end),
    location: raw.match(/(?:地点|地址|location|room|教室)[:：]?\s*([^,，。\n]+)/i)?.[1] || '',
    confidence: uncertain.length === 0 ? 0.92 : 0.62,
    uncertain_fields: uncertain,
    need_user_confirm: uncertain.length > 0,
    conflicts: [],
    reason: uncertain.length === 0 ? 'Parsed explicit date and time from shared text.' : 'Some fields were inferred and should be confirmed.',
    raw_text: raw
  };
}

function unfoldIcsLine(text) {
  return String(text || '').replace(/\r?\n[ \t]/g, '');
}

function parseIcs(icsText, userId) {
  const text = unfoldIcsLine(icsText);
  const blocks = text.match(/BEGIN:VEVENT[\s\S]*?END:VEVENT/g) || [];
  return blocks.map(block => {
    const read = key => {
      const regex = new RegExp(`^${key}(?:;[^:]+)?:([\\s\\S]*?)$`, 'mi');
      const match = block.match(regex);
      return match ? match[1].trim() : '';
    };
    const start = toDate(read('DTSTART'));
    const end = toDate(read('DTEND')) || (start ? addMinutes(start, 60) : null);
    return {
      id: nextEventId++,
      user_id: Number(userId),
      title: read('SUMMARY') || 'Imported calendar event',
      start_time: start ? formatDateTime(start) : '2026-06-01 09:00:00',
      end_time: end ? formatDateTime(end) : '2026-06-01 10:00:00',
      type: 'normal',
      source: 'ics',
      external_uid: read('UID'),
      timezone: 'Asia/Shanghai',
      reminder_minutes: [10],
      rrule: read('RRULE') || '',
      sync_status: 'pending',
      system_calendar_event_id: ''
    };
  });
}

function recommendSlots(userId, date, candidates) {
  const freeSlots = getFreeSlotsForDate(userId, date);
  const undone = (candidates && candidates.length ? candidates : subTasks)
    .filter(item => !item.completed)
    .sort((a, b) => String(a.due_date).localeCompare(String(b.due_date)));

  const result = [];
  freeSlots.forEach(slot => {
    const task = undone.find(item => !result.some(used => used.subtask_id === item.id) && Number(item.estimated_duration || 0) <= slot.minutes);
    if (!task) {
      return;
    }
    const start = toDate(slot.start);
    const end = addMinutes(start, Number(task.estimated_duration || 60));
    result.push({
      subtask_id: task.id,
      title: task.title,
      start_time: formatDateTime(start),
      end_time: formatDateTime(end),
      reason: 'Fits the free slot and has the nearest due date.'
    });
  });
  return result;
}

function reschedulePlan(body, providedFreeSlots) {
  const subtasksInput = Array.isArray(body.subtasks) && body.subtasks.length > 0 ? body.subtasks : subTasks;
  const undone = subtasksInput
    .filter(item => !(item.completed || item.is_completed === 1))
    .sort((a, b) => String(a.due_date || a.deadline).localeCompare(String(b.due_date || b.deadline)));
  const date = String(body.date || body.reference_date || datePart(formatDateTime(new Date())));
  const freeSlots = Array.isArray(providedFreeSlots) ? providedFreeSlots : getFreeSlotsForDate(Number(body.user_id || 1), date);
  const adjustments = [];
  freeSlots.forEach(slot => {
    const task = undone.find(item => !adjustments.some(used => used.subtask_id === Number(item.id)) && Number(item.estimated_duration || item.estimatedMinutes || 60) <= slot.minutes);
    if (!task) {
      return;
    }
    const start = toDate(slot.start);
    const duration = Number(task.estimated_duration || task.estimatedMinutes || 60);
    const end = addMinutes(start, duration);
    const due = String(task.due_date || task.deadline || date).slice(0, 10);
    adjustments.push({
      subtask_id: Number(task.id),
      title: task.title,
      action: String(due) < date ? 'delay' : 'keep',
      new_due_date: due < date ? date : due,
      recommended_start_time: formatDateTime(start),
      recommended_end_time: formatDateTime(end),
      reason: due < date ? 'Task is behind schedule, so it is moved into the nearest available slot.' : 'Task fits the available slot and keeps the original DDL rhythm.',
      risk_level: due <= date ? 'high' : 'medium'
    });
  });
  const finalDeadline = String(body.final_ddl || body.deadline || body.goal?.final_ddl || '').slice(0, 10);
  const warnings = [];
  if (finalDeadline && undone.length > adjustments.length) {
    warnings.push({
      level: 'high',
      message: `${undone.length - adjustments.length} unfinished subtasks are not scheduled before the current planning window.`
    });
  }
  if (finalDeadline && finalDeadline <= date) {
    warnings.push({
      level: 'high',
      message: 'The final DDL is today or already past; reduce scope or add more available time.'
    });
  }
  return {
    adjustments,
    warnings,
    summary: adjustments.length > 0 ? `${adjustments.length} unfinished subtasks were placed into available slots.` : 'No suitable free slot found for current unfinished subtasks.'
  };
}

function dashboard(userId, date) {
  const longEvents = longTermEvents.filter(item => item.user_id === Number(userId)).map(enrichLongEvent);
  const todayEvents = events.filter(item => item.user_id === Number(userId) && datePart(item.start_time) === date);
  const allSubtasks = subTasks.filter(task => longEvents.some(goal => goal.id === task.long_term_event_id));
  const pending = allSubtasks.filter(task => !task.completed).sort((a, b) => String(a.due_date).localeCompare(String(b.due_date)));
  const recommendation = recommendSlots(userId, date, pending)[0] || null;
  const freeSlots = getFreeSlotsForDate(userId, date);
  const riskGoals = longEvents.filter(goal => {
    const ddl = toDate(`${goal.final_ddl} 23:59:00`);
    const daysLeft = ddl ? Math.ceil((ddl.getTime() - Date.now()) / 86400000) : 999;
    return daysLeft <= 3 && goal.progress < 80;
  });

  return {
    date,
    long_events: longEvents,
    today_events: todayEvents,
    pending_subtasks: pending.map(serializeSubTask),
    free_slots: freeSlots,
    today_recommendation: recommendation,
    ddl_warnings: riskGoals.map(goal => ({
      long_term_event_id: goal.id,
      title: goal.title,
      final_ddl: goal.final_ddl,
      progress: goal.progress,
      message: `DDL is close. Current progress is ${goal.progress}%.`
    })),
    daily_report: {
      summary: `${todayEvents.length} events today, ${pending.length} subtasks pending.`,
      suggestion: recommendation ? `Use ${recommendation.start_time.slice(11, 16)}-${recommendation.end_time.slice(11, 16)} for ${recommendation.title}.` : 'No suitable free slot found today.'
    }
  };
}

const aiService = createAiService({
  decomposeLongEvent,
  recommendSlots,
  parseScheduleText: parseScheduleTextEnhanced,
  reschedule: reschedulePlan,
  getFreeSlotsForDate,
  subTasks,
  nextIntakeId: () => nextIntakeId++
});

function getLocalAddresses() {
  const addresses = [];
  const interfaces = os.networkInterfaces();
  Object.keys(interfaces).forEach(name => {
    interfaces[name].forEach(item => {
      if (item.family === 'IPv4' && !item.internal) {
        addresses.push(item.address);
      }
    });
  });
  return addresses;
}

async function handleRequest(req, res) {
  const url = new URL(req.url, `http://${req.headers.host}`);
  const path = url.pathname;

  if (req.method === 'OPTIONS') {
    sendJson(res, 200, { code: 0, message: 'ok', data: null });
    return;
  }

  if (req.method === 'GET' && path === '/api/health') {
    sendOk(res, null);
    return;
  }

  if (req.method === 'POST' && path === '/api/auth/register') {
    const body = await readJson(req);
    const phone = String(body.phone || '').trim();
    const password = String(body.password || '').trim();
    if (!phone || !password) {
      sendJson(res, 400, { code: 400, message: 'phone and password are required', data: null });
      return;
    }
    const existing = users.find(item => item.phone === phone);
    if (existing) {
      sendJson(res, 409, { code: 409, message: 'phone already registered', data: null });
      return;
    }
    const user = {
      id: nextUserId++,
      phone,
      password,
      nickname: String(body.nickname || `User ${phone.slice(-4)}`)
    };
    users.push(user);
    saveState();
    sendOk(res, {
      token: createToken(user),
      user: publicUser(user)
    }, 'registered');
    return;
  }

  if (req.method === 'POST' && path === '/api/auth/login') {
    const body = await readJson(req);
    const phone = String(body.phone || '').trim();
    const password = String(body.password || '').trim();
    const user = users.find(item => item.phone === phone && item.password === password);
    if (!user) {
      sendJson(res, 401, { code: 401, message: 'invalid phone or password', data: null });
      return;
    }
    sendOk(res, {
      token: createToken(user),
      user: publicUser(user)
    }, 'logged in');
    return;
  }

  if (req.method === 'GET' && path === '/api/ai/status') {
    sendOk(res, aiService.status());
    return;
  }

  if (req.method === 'GET' && path === '/api/events') {
    const userId = Number(url.searchParams.get('user_id'));
    const date = url.searchParams.get('date');
    const result = events.filter(item => item.user_id === userId && (!date || datePart(item.start_time) === date));
    sendOk(res, result);
    return;
  }

  if (req.method === 'POST' && (path === '/api/event' || path === '/api/events')) {
    const body = await readJson(req);
    const event = {
      id: nextEventId++,
      user_id: Number(body.user_id),
      title: String(body.title || ''),
      start_time: String(body.start_time || ''),
      end_time: String(body.end_time || ''),
      type: String(body.type || 'normal'),
      related_long_event_id: body.related_long_event_id ? Number(body.related_long_event_id) : undefined,
      related_subtask_id: body.related_subtask_id ? Number(body.related_subtask_id) : undefined,
      source: String(body.source || 'manual'),
      location: String(body.location || ''),
      description: String(body.description || ''),
      timezone: String(body.timezone || 'Asia/Shanghai'),
      reminder_minutes: Array.isArray(body.reminder_minutes) ? body.reminder_minutes.map(Number) : [],
      rrule: String(body.rrule || ''),
      system_calendar_event_id: String(body.system_calendar_event_id || ''),
      sync_status: String(body.sync_status || 'pending')
    };
    events.push(event);
    saveState();
    sendOk(res, { id: event.id }, '添加成功');
    return;
  }

  const eventDeleteMatch = path.match(/^\/api\/events?\/(\d+)$/);
  if (req.method === 'PATCH' && eventDeleteMatch) {
    const body = await readJson(req);
    const id = Number(eventDeleteMatch[1]);
    const item = events.find(event => event.id === id);
    if (!item) {
      sendJson(res, 404, { code: 404, message: 'event not found', data: null });
      return;
    }
    ['title', 'start_time', 'end_time', 'type', 'source', 'location', 'description', 'timezone', 'rrule', 'system_calendar_event_id', 'sync_status'].forEach(key => {
      if (Object.prototype.hasOwnProperty.call(body, key)) {
        item[key] = body[key];
      }
    });
    if (Array.isArray(body.reminder_minutes)) {
      item.reminder_minutes = body.reminder_minutes.map(Number);
    }
    saveState();
    sendOk(res, null, '更新成功');
    return;
  }

  if (req.method === 'DELETE' && eventDeleteMatch) {
    const id = Number(eventDeleteMatch[1]);
    const index = events.findIndex(item => item.id === id);
    if (index < 0) {
      sendJson(res, 404, { code: 404, message: 'event not found', data: null });
      return;
    }
    const deleted = events.splice(index, 1)[0];
    saveState();
    sendOk(res, deleted, 'deleted');
    return;
  }

  if (req.method === 'GET' && path === '/api/long-term-events') {
    const userId = Number(url.searchParams.get('user_id'));
    sendOk(res, longTermEvents.filter(item => item.user_id === userId).map(enrichLongEvent));
    return;
  }

  if (req.method === 'POST' && path === '/api/long-term-events') {
    const body = await readJson(req);
    const item = {
      id: nextLongEventId++,
      user_id: Number(body.user_id),
      title: String(body.title || ''),
      description: String(body.description || body.materialText || ''),
      final_ddl: String(body.final_ddl || body.deadline || '').slice(0, 10),
      event_kind: String(body.event_kind || 'long_term'),
      status: 'active',
      created_at: formatDateTime(new Date())
    };
    longTermEvents.push(item);
    saveState();
    sendOk(res, { id: item.id }, '创建成功');
    return;
  }

  const longEventProgressMatch = path.match(/^\/api\/long-term-events\/(\d+)\/progress$/);
  if (req.method === 'GET' && longEventProgressMatch) {
    const id = Number(longEventProgressMatch[1]);
    const items = getSubtasksForLongEvent(id);
    const completed = items.filter(item => item.completed).length;
    sendOk(res, {
      total: items.length,
      completed: String(completed),
      progress: progressOf(id)
    });
    return;
  }

  const longEventDetailMatch = path.match(/^\/api\/long-term-events\/(\d+)$/);
  if (req.method === 'GET' && longEventDetailMatch) {
    const id = Number(longEventDetailMatch[1]);
    const item = longTermEvents.find(event => event.id === id);
    if (!item) {
      sendJson(res, 404, { code: 404, message: 'long-term event not found', data: null });
      return;
    }
    const items = getSubtasksForLongEvent(id);
    const completed = items.filter(task => task.completed).length;
    sendOk(res, {
      event: {
        id: item.id,
        user_id: item.user_id,
        title: item.title,
        description: item.description,
        final_ddl: item.final_ddl,
        status: item.status
      },
      sub_tasks: items.map(serializeSubTask),
      progress: progressOf(id),
      total_subtasks: items.length,
      completed_subtasks: completed
    });
    return;
  }

  const longEventDeleteMatch = path.match(/^\/api\/long-term-events\/(\d+)$/);
  if (req.method === 'DELETE' && longEventDeleteMatch) {
    const id = Number(longEventDeleteMatch[1]);
    const index = longTermEvents.findIndex(item => item.id === id);
    if (index < 0) {
      sendJson(res, 404, { code: 404, message: 'long-term event not found', data: null });
      return;
    }
    const deleted = longTermEvents.splice(index, 1)[0];
    for (let i = subTasks.length - 1; i >= 0; i--) {
      if (subTasks[i].long_term_event_id === id) {
        subTasks.splice(i, 1);
      }
    }
    for (let i = events.length - 1; i >= 0; i--) {
      if (events[i].related_long_event_id === id) {
        events.splice(i, 1);
      }
    }
    saveState();
    sendOk(res, deleted, 'deleted');
    return;
  }

  if (req.method === 'GET' && path === '/api/sub-tasks') {
    const longEventId = Number(url.searchParams.get('long_term_event_id'));
    const result = longEventId ? subTasks.filter(item => item.long_term_event_id === longEventId) : subTasks;
    sendOk(res, result.map(serializeSubTask));
    return;
  }

  if (req.method === 'POST' && path === '/api/sub-tasks') {
    const body = await readJson(req);
    const item = {
      id: nextSubTaskId++,
      long_term_event_id: Number(body.long_term_event_id),
      title: String(body.title || ''),
      due_date: String(body.due_date || '').slice(0, 10),
      estimated_duration: Number(body.estimated_duration || 0),
      completed: Boolean(body.completed),
      recommended_start_time: body.recommended_start_time,
      recommended_end_time: body.recommended_end_time,
      source: String(body.source || 'manual')
    };
    subTasks.push(item);
    saveState();
    sendOk(res, { id: item.id }, '添加成功');
    return;
  }

  const subTaskPatchMatch = path.match(/^\/api\/sub-tasks\/(\d+)$/);
  if (req.method === 'PATCH' && subTaskPatchMatch) {
    const body = await readJson(req);
    const id = Number(subTaskPatchMatch[1]);
    const item = subTasks.find(task => task.id === id);
    if (!item) {
      sendJson(res, 404, { code: 404, message: 'subtask not found', data: null });
      return;
    }
    if (typeof body.completed === 'boolean') {
      item.completed = body.completed;
      item.completed_at = body.completed ? formatDateTime(new Date()) : null;
    }
    if (typeof body.is_completed === 'number') {
      item.completed = body.is_completed === 1;
      item.completed_at = item.completed ? formatDateTime(new Date()) : null;
    }
    ['title', 'due_date', 'estimated_duration', 'recommended_start_time', 'recommended_end_time'].forEach(key => {
      if (Object.prototype.hasOwnProperty.call(body, key)) {
        item[key] = body[key];
      }
    });
    saveState();
    sendOk(res, null, '更新成功');
    return;
  }

  const subTaskDeleteMatch = path.match(/^\/api\/sub-tasks\/(\d+)$/);
  if (req.method === 'DELETE' && subTaskDeleteMatch) {
    const id = Number(subTaskDeleteMatch[1]);
    const index = subTasks.findIndex(item => item.id === id);
    if (index < 0) {
      sendJson(res, 404, { code: 404, message: 'subtask not found', data: null });
      return;
    }
    const deleted = subTasks.splice(index, 1)[0];
    for (let i = events.length - 1; i >= 0; i--) {
      if (events[i].related_subtask_id === id) {
        events.splice(i, 1);
      }
    }
    saveState();
    sendOk(res, deleted, 'deleted');
    return;
  }

  if (req.method === 'GET' && path === '/api/free-slots') {
    const userId = Number(url.searchParams.get('user_id'));
    const date = url.searchParams.get('date') || datePart(formatDateTime(new Date()));
    sendOk(res, getFreeSlotsForDate(userId, date));
    return;
  }

  if (req.method === 'POST' && path === '/api/reminders') {
    const body = await readJson(req);
    const item = {
      id: nextReminderId++,
      user_id: Number(body.user_id || 1),
      event_id: body.event_id ? Number(body.event_id) : null,
      long_term_event_id: body.long_term_event_id ? Number(body.long_term_event_id) : null,
      remind_at: body.remind_at ? String(body.remind_at) : '',
      reminder_minutes: Array.isArray(body.reminder_minutes) ? body.reminder_minutes.map(Number) : [],
      channel: String(body.channel || 'local'),
      enabled: body.enabled !== false,
      created_at: formatDateTime(new Date())
    };
    reminders.push(item);
    saveState();
    sendOk(res, item, 'reminder created');
    return;
  }

  if (req.method === 'GET' && path === '/api/reminders') {
    const userId = Number(url.searchParams.get('user_id') || 1);
    sendOk(res, reminders.filter(item => item.user_id === userId));
    return;
  }

  if (req.method === 'POST' && path === '/api/devices/register-push-token') {
    const body = await readJson(req);
    const item = {
      user_id: Number(body.user_id || 1),
      push_token: String(body.push_token || ''),
      device_id: String(body.device_id || ''),
      platform: String(body.platform || 'harmonyos'),
      updated_at: formatDateTime(new Date())
    };
    const index = deviceTokens.findIndex(token => token.user_id === item.user_id && token.device_id === item.device_id);
    if (index >= 0) {
      deviceTokens[index] = item;
    } else {
      deviceTokens.push(item);
    }
    saveState();
    sendOk(res, item, 'push token registered');
    return;
  }

  if (req.method === 'POST' && path === '/api/ai/decompose') {
    const body = await readJson(req);
    const result = await aiService.decomposeLongEvent(body);
    sendOk(res, { subtasks: result.data });
    return;
  }

  if (req.method === 'POST' && path === '/api/ai/recommend-slots') {
    const body = await readJson(req);
    const userId = Number(body.user_id || body.userId || 1);
    const date = String(body.date || datePart(formatDateTime(new Date())));
    const result = await aiService.recommendSlots(userId, date, body.subtasks);
    sendOk(res, { recommendations: result.data });
    return;
  }

  if (req.method === 'POST' && path === '/api/ai/reschedule') {
    const body = await readJson(req);
    const result = await aiService.reschedule(body);
    sendOk(res, result.data);
    return;
  }

  if (req.method === 'POST' && path === '/api/intake/parse') {
    const body = await readJson(req);
    const result = await aiService.parseSchedule(body);
    const parsed = result.data;
    intakeRecords.push(parsed);
    saveState();
    sendOk(res, parsed);
    return;
  }

  if (req.method === 'POST' && path === '/api/intake/parse-image') {
    const body = await readJson(req);
    const ocrText = String(body.image_ocr_text || body.text || '2026-06-05 19:30-20:30 Screenshot schedule');
    const result = await aiService.parseSchedule({
      user_id: body.user_id,
      source: body.source || 'screenshot',
      text: ocrText,
      timezone: body.timezone || 'Asia/Shanghai'
    });
    const parsed = {
      ...result.data,
      source: body.source || 'screenshot',
      image_received: Boolean(body.image_base64),
      need_user_confirm: result.data.confidence < 0.8
    };
    intakeRecords.push(parsed);
    saveState();
    sendOk(res, parsed);
    return;
  }

  if (req.method === 'POST' && path === '/api/intake/confirm') {
    const body = await readJson(req);
    const event = {
      id: nextEventId++,
      user_id: Number(body.user_id || 1),
      title: String(body.title || 'Imported schedule'),
      start_time: String(body.start_time || ''),
      end_time: String(body.end_time || ''),
      type: 'normal',
      source: String(body.source || 'intake'),
      location: String(body.location || ''),
      description: String(body.description || ''),
      timezone: String(body.timezone || 'Asia/Shanghai'),
      reminder_minutes: Array.isArray(body.reminder_minutes) ? body.reminder_minutes.map(Number) : [10],
      rrule: String(body.rrule || ''),
      system_calendar_event_id: String(body.system_calendar_event_id || ''),
      sync_status: String(body.sync_status || 'pending'),
      ai_confidence: Number(body.confidence || 0)
    };
    events.push(event);
    saveState();
    sendOk(res, { id: event.id }, '添加成功');
    return;
  }

  if (req.method === 'POST' && path === '/api/calendar/import') {
    const body = await readJson(req);
    const userId = Number(body.user_id || 1);
    if (body.type === 'ics' || body.ics_text) {
      const imported = parseIcs(body.ics_text || body.content || '', userId);
      imported.forEach(item => events.push(item));
      saveState();
      sendOk(res, { imported_count: imported.length, events: imported });
      return;
    }
    if (body.type === 'system_calendar') {
      const imported = parseIcs(body.content || body.ics_text || '', userId);
      const result = imported.length > 0 ? imported : [
        {
          id: nextEventId++,
          user_id: userId,
          title: '系统日历：课程讲座',
          start_time: '2026-06-04 09:00:00',
          end_time: '2026-06-04 10:30:00',
          type: 'normal',
          source: 'system_calendar',
          timezone: 'Asia/Shanghai',
          reminder_minutes: [10],
          rrule: '',
          sync_status: 'synced',
          system_calendar_event_id: 'demo-system-calendar-course'
        },
        {
          id: nextEventId++,
          user_id: userId,
          title: '系统日历：社团讨论',
          start_time: '2026-06-05 18:00:00',
          end_time: '2026-06-05 19:00:00',
          type: 'normal',
          source: 'system_calendar',
          timezone: 'Asia/Shanghai',
          reminder_minutes: [10],
          rrule: '',
          sync_status: 'synced',
          system_calendar_event_id: 'demo-system-calendar-club'
        }
      ];
      result.forEach(item => {
        item.source = 'system_calendar';
        item.sync_status = item.sync_status || 'synced';
        events.push(item);
      });
      saveState();
      sendOk(res, { imported_count: result.length, events: result, note: 'System calendar demo imported.' });
      return;
    }
    if (body.type === 'url' || body.type === 'caldav' || body.type === 'exchange') {
      const event = {
        id: nextEventId++,
        user_id: userId,
        title: `${String(body.type).toUpperCase()} calendar subscription`,
        start_time: '2026-06-02 09:00:00',
        end_time: '2026-06-02 10:00:00',
        type: 'normal',
        source: String(body.type),
        external_url: body.url,
        timezone: 'Asia/Shanghai',
        reminder_minutes: [10],
        rrule: '',
        sync_status: 'pending',
        system_calendar_event_id: ''
      };
      events.push(event);
      saveState();
      sendOk(res, { imported_count: 1, events: [event], note: 'Local demo subscription imported as sample event.' });
      return;
    }
    sendJson(res, 400, { code: 400, message: 'unsupported import type', data: null });
    return;
  }

  if (req.method === 'GET' && path === '/api/dashboard') {
    const userId = Number(url.searchParams.get('user_id') || 1);
    const date = url.searchParams.get('date') || datePart(formatDateTime(new Date()));
    sendOk(res, dashboard(userId, date));
    return;
  }

  if (req.method === 'GET' && path === '/api/daily-report') {
    const userId = Number(url.searchParams.get('user_id') || 1);
    const date = url.searchParams.get('date') || datePart(formatDateTime(new Date()));
    sendOk(res, dashboard(userId, date).daily_report);
    return;
  }

  sendJson(res, 404, { code: 404, message: `Cannot ${req.method} ${path}`, data: null });
}

loadState();

const server = http.createServer((req, res) => {
  handleRequest(req, res).catch(error => {
    sendJson(res, 500, { code: 500, message: error.message, data: null });
  });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Local backend listening on http://127.0.0.1:${PORT}`);
  getLocalAddresses().forEach(address => {
    console.log(`LAN URL: http://${address}:${PORT}`);
  });
});
