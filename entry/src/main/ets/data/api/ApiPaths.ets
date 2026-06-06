export interface ApiPathMap {
  health: string
  login: string
  register: string
  addEvent: string
  events: string
  reminders: string
  devicesRegisterPushToken: string
  longTermEvents: string
  subTasks: string
  freeSlots: string
  aiStatus: string
  aiDecompose: string
  aiRecommendSlots: string
  aiReschedule: string
  intakeParse: string
  intakeParseImage: string
  intakeConfirm: string
  calendarImport: string
  dashboard: string
  dailyReport: string
}

export const ApiPaths: ApiPathMap = {
  health: '/api/health',
  login: '/api/auth/login',
  register: '/api/auth/register',
  addEvent: '/api/event',
  events: '/api/events',
  reminders: '/api/reminders',
  devicesRegisterPushToken: '/api/devices/register-push-token',
  longTermEvents: '/api/long-term-events',
  subTasks: '/api/sub-tasks',
  freeSlots: '/api/free-slots',
  aiStatus: '/api/ai/status',
  aiDecompose: '/api/ai/decompose',
  aiRecommendSlots: '/api/ai/recommend-slots',
  aiReschedule: '/api/ai/reschedule',
  intakeParse: '/api/intake/parse',
  intakeParseImage: '/api/intake/parse-image',
  intakeConfirm: '/api/intake/confirm',
  calendarImport: '/api/calendar/import',
  dashboard: '/api/dashboard',
  dailyReport: '/api/daily-report'
}
