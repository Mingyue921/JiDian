import { apiClient, ApiResponse } from './ApiClient'
import { ApiPaths } from './ApiPaths'
import { SessionUser } from '../session/SessionStore'

export interface AuthPayload {
  phone: string
  password: string
  nickname?: string
}

export interface AuthData {
  token: string
  user: SessionUser
}

export interface CreateEventPayload {
  user_id: number
  title: string
  start_time: string
  end_time: string
  location?: string
  description?: string
  timezone?: string
  reminder_minutes?: number[]
  rrule?: string
  system_calendar_event_id?: string
  sync_status?: string
  type?: string
  related_long_event_id?: number
  related_subtask_id?: number
  source?: string
}

export interface UpdateEventPayload {
  title?: string
  start_time?: string
  end_time?: string
  location?: string
  description?: string
  timezone?: string
  reminder_minutes?: number[]
  rrule?: string
  system_calendar_event_id?: string
  sync_status?: string
  type?: string
  source?: string
}

export interface CreateLongTermEventPayload {
  user_id: number
  title: string
  description: string
  final_ddl: string
}

export interface CreateSubTaskPayload {
  long_term_event_id: number
  title: string
  due_date: string
  estimated_duration: number
  completed?: boolean
  recommended_start_time?: string
  recommended_end_time?: string
  source?: string
}

export interface UpdateSubTaskPayload {
  completed?: boolean
  is_completed?: number
  title?: string
  due_date?: string
  estimated_duration?: number
  recommended_start_time?: string
  recommended_end_time?: string
}

export interface AiDecomposePayload {
  user_id: number
  title: string
  deadline: string
  materialText: string
  dailyAvailableMinutes: number
}

export interface AiReschedulePayload {
  user_id: number
  date: string
  final_ddl?: string
  daily_available_minutes?: number
  goal?: object
  subtasks?: object[]
  events?: object[]
  free_slots?: object[]
}

export interface IntakeParsePayload {
  user_id: number
  source: string
  text?: string
  raw_text?: string
  image_ocr_text?: string
  timezone?: string
}

export interface IntakeParseImagePayload {
  user_id: number
  source: string
  image_base64?: string
  image_ocr_text?: string
  timezone?: string
}

export interface IntakeConfirmPayload {
  user_id: number
  title: string
  start_time: string
  end_time: string
  location?: string
  description?: string
  confidence?: number
  reminder_minutes?: number[]
  source?: string
}

export interface CalendarImportPayload {
  user_id: number
  type: string
  url?: string
  ics_text?: string
  content?: string
}

export interface ReminderPayload {
  user_id: number
  event_id?: number
  long_term_event_id?: number
  remind_at?: string
  reminder_minutes?: number[]
  channel: string
  enabled: boolean
}

export interface PushTokenPayload {
  user_id: number
  push_token: string
  device_id?: string
  platform: string
}

export class BackendApi {
  setBaseUrl(baseUrl: string): void {
    apiClient.setBaseUrl(baseUrl)
  }

  setToken(token: string): void {
    apiClient.setToken(token)
  }

  health(): Promise<ApiResponse> {
    return apiClient.get(ApiPaths.health)
  }

  login(payload: AuthPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.login, JSON.stringify(payload))
  }

  register(payload: AuthPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.register, JSON.stringify(payload))
  }

  createEvent(payload: CreateEventPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.addEvent, JSON.stringify(payload))
  }

  getEvents(userId: number, date: string): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.events}?user_id=${userId}&date=${date}`)
  }

  deleteEvent(id: number): Promise<ApiResponse> {
    return apiClient.delete(`${ApiPaths.events}/${id}`)
  }

  updateEvent(id: number, payload: UpdateEventPayload): Promise<ApiResponse> {
    return apiClient.patch(`${ApiPaths.events}/${id}`, JSON.stringify(payload))
  }

  createLongTermEvent(payload: CreateLongTermEventPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.longTermEvents, JSON.stringify(payload))
  }

  getLongTermEvents(userId: number): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.longTermEvents}?user_id=${userId}`)
  }

  getLongTermEventDetail(id: number): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.longTermEvents}/${id}`)
  }

  getLongTermEventProgress(id: number): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.longTermEvents}/${id}/progress`)
  }

  deleteLongTermEvent(id: number): Promise<ApiResponse> {
    return apiClient.delete(`${ApiPaths.longTermEvents}/${id}`)
  }

  createSubTask(payload: CreateSubTaskPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.subTasks, JSON.stringify(payload))
  }

  getSubTasks(longTermEventId: number): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.subTasks}?long_term_event_id=${longTermEventId}`)
  }

  updateSubTask(id: number, payload: UpdateSubTaskPayload): Promise<ApiResponse> {
    return apiClient.patch(`${ApiPaths.subTasks}/${id}`, JSON.stringify(payload))
  }

  deleteSubTask(id: number): Promise<ApiResponse> {
    return apiClient.delete(`${ApiPaths.subTasks}/${id}`)
  }

  getFreeSlots(userId: number, date: string): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.freeSlots}?user_id=${userId}&date=${date}`)
  }

  createReminder(payload: ReminderPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.reminders, JSON.stringify(payload))
  }

  registerPushToken(payload: PushTokenPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.devicesRegisterPushToken, JSON.stringify(payload))
  }

  aiStatus(): Promise<ApiResponse> {
    return apiClient.get(ApiPaths.aiStatus)
  }

  aiDecompose(payload: AiDecomposePayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.aiDecompose, JSON.stringify(payload))
  }

  aiRecommendSlots(userId: number, date: string): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.aiRecommendSlots, JSON.stringify({
      user_id: userId,
      date: date
    }))
  }

  aiReschedule(payload: AiReschedulePayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.aiReschedule, JSON.stringify(payload))
  }

  parseIntake(payload: IntakeParsePayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.intakeParse, JSON.stringify(payload))
  }

  parseIntakeImage(payload: IntakeParseImagePayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.intakeParseImage, JSON.stringify(payload))
  }

  confirmIntake(payload: IntakeConfirmPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.intakeConfirm, JSON.stringify(payload))
  }

  importCalendar(payload: CalendarImportPayload): Promise<ApiResponse> {
    return apiClient.post(ApiPaths.calendarImport, JSON.stringify(payload))
  }

  getDashboard(userId: number, date: string): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.dashboard}?user_id=${userId}&date=${date}`)
  }

  getDailyReport(userId: number, date: string): Promise<ApiResponse> {
    return apiClient.get(`${ApiPaths.dailyReport}?user_id=${userId}&date=${date}`)
  }
}

export const backendApi = new BackendApi()
