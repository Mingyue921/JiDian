function decomposePrompt(body) {
  return [
    {
      role: 'system',
      content: [
        'You are the AI planning service for JiDian, a schedule and long-term goal app.',
        'Return only JSON. Do not include markdown.',
        'Output schema: {"subtasks":[{"title":"string","due_date":"YYYY-MM-DD","estimated_duration":number,"completed":false,"reason":"string"}]}.',
        'Rules: create 4 to 7 executable subtasks, keep each title concise, due dates must not be later than the final deadline, durations are minutes.'
      ].join('\n')
    },
    {
      role: 'user',
      content: JSON.stringify({
        goal_title: body.title,
        final_deadline: body.deadline || body.final_ddl,
        material: body.materialText || body.description || '',
        daily_available_minutes: body.dailyAvailableMinutes || body.daily_available_minutes || 120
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
        'Output schema: {"title":"string","start_time":"YYYY-MM-DD HH:mm:ss","end_time":"YYYY-MM-DD HH:mm:ss","location":"string","confidence":number}.',
        'If end time is missing, infer a reasonable 60 minute duration. If date is missing, use 2026-06-04.'
      ].join('\n')
    },
    {
      role: 'user',
      content: JSON.stringify({
        source: body.source || 'text_share',
        text: body.text || body.raw_text || body.image_ocr_text || ''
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
        'Output schema: {"recommendations":[{"subtask_id":number,"title":"string","start_time":"YYYY-MM-DD HH:mm:ss","end_time":"YYYY-MM-DD HH:mm:ss","reason":"string"}]}.',
        'Use only the provided free slots and pending subtasks. Prefer earlier due dates and tasks that fit the slot.'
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
  recommendPrompt
};
