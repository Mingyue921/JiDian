# JiDian Local Backend

Local mock backend for the JiDian A3 demo. It implements the end-to-end contest story:

- manual schedule creation
- long-term events
- AI subtask decomposition
- subtask checkbox updates
- free-slot recommendation
- screenshot/chat text intake parsing
- ICS/URL/CalDAV/Exchange import demo
- dashboard and daily report

The HarmonyOS app never calls a model directly. AI is centralized in this backend:

```text
entry frontend -> local-backend business API -> aiService -> modelClient -> AI provider
                                                 -> local fallback rules
```

This keeps API keys out of the app, lets the team replace models without changing ArkTS pages, and keeps the demo stable when network/model calls fail.

## Start

```powershell
node .\local-backend\server.js
```

Default port: `3000`.

Runtime data is persisted to `local-backend/data.json` by default, so created goals, schedules, imported items, and checked sub-tasks survive a backend restart. For tests, override it:

```powershell
$env:DATA_FILE="$env:TEMP\jidian-test-data.json"; node .\local-backend\server.js
```

Health check:

```text
http://127.0.0.1:3000/api/health
```

AI status:

```text
http://127.0.0.1:3000/api/ai/status
```

Without model configuration it returns mock mode and uses local fallback rules.

## AI Provider

The backend supports any OpenAI-compatible chat completions API. Configure these environment variables before starting the server:

```powershell
$env:AI_API_KEY="your-api-key"
$env:AI_BASE_URL="https://api.openai.com/v1"
$env:AI_MODEL="gpt-4o-mini"
node .\local-backend\server.js
```

For other providers, use their OpenAI-compatible base URL and model name. If `AI_API_KEY` is missing, `AI_PROVIDER=mock`, or the request fails, `local-backend/ai/aiService.js` automatically falls back to deterministic local rules in `server.js`.

Implemented AI capabilities:

- `POST /api/ai/decompose`: generate structured sub-tasks from a long-term goal, DDL, materials, and daily available minutes. The result includes priority, dependency ids, checkpoint flags, risk level, and critical-path metadata for DAG-style planning.
- `POST /api/ai/recommend-slots`: recommend sub-tasks into free calendar slots with priority score, energy match, risk level, and a user-facing reason.
- `POST /api/ai/reschedule`: dynamically adjust unfinished sub-tasks from completion status, DDL risk, free slots, and task dependencies.
- `POST /api/intake/parse`: parse chat/OCR/share text into a calendar event candidate. The result includes confidence, uncertain fields, conflict placeholders, and whether user confirmation is needed.

Before calling the model, the backend sanitizes common sensitive fields such as phone numbers, email addresses, ID-card-like numbers, student ids, QQ-like ids, selected names, and addresses. Model output is then normalized and validated before being returned to the app. If model output is invalid or the model request fails, local deterministic rules are used.

Response follows the Apifox contract:

```json
{
  "code": 0,
  "message": "ok",
  "data": null
}
```

For a phone or emulator, use the LAN URL printed by the server and update `entry/src/main/ets/data/api/ApiClient.ets`.

## Implemented APIs

- `GET /api/health`
- `POST /api/event`

```json
{
  "user_id": 1,
  "title": "开会",
  "start_time": "2026-06-01 10:00:00",
  "end_time": "2026-06-01 11:00:00"
}
```

- `POST /api/events`
- `GET /api/events?user_id=1&date=2026-06-01`
- `PATCH /api/events/:id`
- `DELETE /api/events/:id`
- `POST /api/long-term-events`
- `GET /api/long-term-events?user_id=1`
- `GET /api/long-term-events/:id`
- `GET /api/long-term-events/:id/progress`
- `DELETE /api/long-term-events/:id`
- `POST /api/sub-tasks`
- `GET /api/sub-tasks?long_term_event_id=1`
- `PATCH /api/sub-tasks/:id`
- `DELETE /api/sub-tasks/:id`
- `GET /api/free-slots?user_id=1&date=2026-06-01`
- `GET /api/ai/status`
- `POST /api/ai/decompose`
- `POST /api/ai/recommend-slots`
- `POST /api/ai/reschedule`
- `POST /api/intake/parse`
- `POST /api/intake/confirm`
- `POST /api/calendar/import`
- `GET /api/dashboard?user_id=1&date=2026-06-01`
- `GET /api/daily-report?user_id=1&date=2026-06-01`
