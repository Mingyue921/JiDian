export type EventType = 'normal' | 'subtask'

export interface User {
  id: string
  nickname: string
}

export interface CalendarEvent {
  id: string
  userId: string
  title: string
  type: EventType
  startTime: string
  endTime: string
  relatedLongEventId?: string
  relatedSubtaskId?: string
}

export interface LongEvent {
  id: string
  userId: string
  title: string
  deadline: string
  materialText: string
  progress: number
  status: 'active' | 'completed' | 'overdue'
  createdAt: string
}

export interface Subtask {
  id: string
  longEventId: string
  title: string
  deadline: string
  estimatedMinutes: number
  completed: boolean
  recommendedStartTime?: string
  recommendedEndTime?: string
}

export interface AiDecomposeRequest {
  userId: string
  title: string
  deadline: string
  materialText: string
  dailyAvailableMinutes: number
}

export interface AiDecomposeResultItem {
  title: string
  deadline: string
  estimatedMinutes: number
  reason?: string
}

export interface AiDecomposeResult {
  subtasks: AiDecomposeResultItem[]
}

export interface AiRecommendSlotRequest {
  userId: string
  date: string
  subtasks: Subtask[]
  busyEvents: CalendarEvent[]
}

export interface AiRecommendSlotResult {
  subtaskId: string
  startTime: string
  endTime: string
  reason: string
}
