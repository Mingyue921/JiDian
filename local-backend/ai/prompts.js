function decomposePrompt(body) {
  return [
    {
      role: 'system',
      content: [
        'You are the AI planning service for JiDian, a schedule and long-term goal app.',
        'Return only JSON. Do not include markdown.',
        'Output schema: {"subtasks":[{"id":"task_1","title":"string","due_date":"YYYY-MM-DD","estimated_duration":number,"priority":"high|medium|low","depends_on":["task_id"],"splittable":boolean,"checkpoint":boolean,"risk_level":"high|medium|low","completed":false,"reason":"string"}]}.',
        'Rules: create 5 to 8 executable subtasks, infer task rhythm backward from the final deadline, add at least one checkpoint/review task, keep titles concise, due dates must not be later than the final deadline, durations are minutes.',
        'Use the uploaded material type when possible: syllabus, contest requirement, thesis brief, exam scope, social-media shared plan, handwritten plan, or chat text.',
        'Dependency rules: depends_on can only reference earlier task ids. Prefer a simple DAG instead of a flat list when tasks naturally depend on each other.'
      ].join('\n')
    },
    {
      role: 'user',
      content: JSON.stringify({
        goal_title: body.title,
        final_deadline: body.deadline || body.final_ddl,
        material: body.materialText || body.description || '',
        daily_available_minutes: body.dailyAvailableMinutes || body.daily_available_minutes || 120,
        user_constraints: body.constraints || body.user_constraints || ''
      })
    }
  ];
}

function intakePrompt(body) {
  return [
    {
      role: 'system',
      content: [
        'You extract one calendar event from shared text, OCR text, or chat messages.',
        'Return only JSON. Do not include markdown.',
        'Output schema: {"title":"string","start_time":"YYYY-MM-DD HH:mm:ss","end_time":"YYYY-MM-DD HH:mm:ss","location":"string","confidence":number,"uncertain_fields":["date|time|title|location"],"need_user_confirm":boolean,"reason":"string"}.',
        'Support natural language and chat logs, such as tomorrow evening, next Wednesday afternoon, Friday night, and one day before DDL.',
        'If end time is missing, infer a reasonable 60 minute duration. If date is missing, use the provided reference_date.',
        'Mark uncertain_fields whenever date, time, title, or location is inferred rather than explicit.'
      ].join('\n')
    },
    {
      role: 'user',
      content: JSON.stringify({
        source: body.source || 'text_share',
        text: body.text || body.raw_text || body.image_ocr_text || '',
        reference_date: body.reference_date || body.date || '2026-06-04',
        timezone: body.timezone || 'Asia/Shanghai',
        existing_events: body.existing_events || []
      })
    }
  ];
}

function recommendPrompt(input) {
  return [
    {
      role: 'system',
      content: [
        'You recommend task time slots for JiDian.',
        'Return only JSON. Do not include markdown.',
        'Output schema: {"recommendations":[{"subtask_id":number,"title":"string","start_time":"YYYY-MM-DD HH:mm:ss","end_time":"YYYY-MM-DD HH:mm:ss","reason":"string","priority_score":number,"energy_match":"deep|light|review","risk_level":"high|medium|low"}]}.',
        'Use only the provided free slots and pending subtasks. Prefer earlier due dates, higher priority, task duration fit, and healthy spacing.',
        'Short slots should receive light/review tasks. Long continuous slots can receive deep tasks. Avoid too-late, too-fragmented, or overly dense plans.'
      ].join('\n')
    },
    {
      role: 'user',
      content: JSON.stringify(input)
    }
  ];
}

function reschedulePrompt(input) {
  return [
    {
      role: 'system',
      content: [
        'You dynamically reschedule a long-term goal for JiDian.',
        'Return only JSON. Do not include markdown.',
        'Output schema: {"adjustments":[{"subtask_id":number,"title":"string","action":"keep|delay|advance|split|merge|drop","new_due_date":"YYYY-MM-DD","recommended_start_time":"YYYY-MM-DD HH:mm:ss","recommended_end_time":"YYYY-MM-DD HH:mm:ss","reason":"string","risk_level":"high|medium|low"}],"warnings":[{"level":"high|medium|low","message":"string"}],"summary":"string"}.',
        'Use completion status, remaining time before DDL, user free slots, dependency order, and task priority.',
        'Do not schedule completed tasks. Do not schedule outside free slots. Warn when the goal is at risk.'
      ].join('\n')
    },
    {
      role: 'user',
      content: JSON.stringify(input)
    }
  ];
}

module.exports = {
  decomposePrompt,
  intakePrompt,
  recommendPrompt,
  reschedulePrompt
};
