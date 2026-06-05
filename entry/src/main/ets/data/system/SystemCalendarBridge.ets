import { calendarManager } from '@kit.CalendarKit'
import { backendApi } from '../api/BackendApi'
import { sessionStore } from '../session/SessionStore'
import { calendarMgr, initCalendarManager } from '../../entryability/EntryAbility'

export interface SystemCalendarSyncResult {
  importedCount: number
  message: string
}

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface ImportResult {
  imported_count: number
}

interface SystemEventCandidate {
  title: string
  startTime: number
  endTime: number
  location?: string
  description?: string
  externalId?: string
}

export class SystemCalendarBridge {
  async requestCalendarPermission(): Promise<boolean> {
    return initCalendarManager()
  }

  private async defaultCalendar(): Promise<calendarManager.Calendar | null> {
    const granted = await this.requestCalendarPermission()
    if (!granted || calendarMgr === null) {
      return null
    }
    return calendarMgr.getCalendar()
  }

  private dateTimeText(timestamp: number): string {
    const date = new Date(timestamp)
    const pad = (value: number): string => value < 10 ? `0${value}` : `${value}`
    return `${date.getFullYear()}${pad(date.getMonth() + 1)}${pad(date.getDate())}T${pad(date.getHours())}${pad(date.getMinutes())}${pad(date.getSeconds())}`
  }

  private escapeIcsText(value: string): string {
    return value
      .replace(/\\/g, '\\\\')
      .replace(/\n/g, '\\n')
      .replace(/,/g, '\\,')
      .replace(/;/g, '\\;')
  }

  private eventsToIcs(events: SystemEventCandidate[]): string {
    const lines: string[] = [
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//JiDian//System Calendar Sync//CN'
    ]
    events.forEach((event: SystemEventCandidate, index: number) => {
      lines.push('BEGIN:VEVENT')
      lines.push(`UID:${event.externalId ? event.externalId : `jidian-system-${index}`}`)
      lines.push(`SUMMARY:${this.escapeIcsText(event.title)}`)
      lines.push(`DTSTART:${this.dateTimeText(event.startTime)}`)
      lines.push(`DTEND:${this.dateTimeText(event.endTime)}`)
      if (event.location) {
        lines.push(`LOCATION:${this.escapeIcsText(event.location)}`)
      }
      if (event.description) {
        lines.push(`DESCRIPTION:${this.escapeIcsText(event.description)}`)
      }
      lines.push('END:VEVENT')
    })
    lines.push('END:VCALENDAR')
    return lines.join('\n')
  }

  readSystemEventsDemo(): string {
    const start = new Date()
    start.setHours(9, 0, 0, 0)
    const end = new Date(start.getTime() + 90 * 60000)
    return this.eventsToIcs([
      {
        title: '系统日历：课程讲座',
        startTime: start.getTime(),
        endTime: end.getTime(),
        location: '教学楼 301',
        externalId: 'jidian-system-calendar-course'
      }
    ])
  }

  async readSystemEvents(): Promise<SystemEventCandidate[]> {
    const calendar = await this.defaultCalendar()
    if (calendar === null) {
      return []
    }
    const start = new Date()
    start.setHours(0, 0, 0, 0)
    const end = new Date(start.getTime() + 14 * 24 * 60 * 60000)
    const filter = calendarManager.EventFilter.filterByTime(start.getTime(), end.getTime())
    const events = await calendar.getEvents(filter)
    return events.map((event: calendarManager.Event): SystemEventCandidate => {
      return {
        title: event.title ? event.title : '系统日历事件',
        startTime: event.startTime,
        endTime: event.endTime,
        description: event.description,
        externalId: event.id ? `${event.id}` : ''
      }
    })
  }

  async syncSystemCalendarToBackend(): Promise<SystemCalendarSyncResult> {
    const events = await this.readSystemEvents()
    const content = events.length > 0 ? this.eventsToIcs(events) : this.readSystemEventsDemo()
    const response = await backendApi.importCalendar({
      user_id: sessionStore.currentUserId(),
      type: 'system_calendar',
      content: content
    })
    const envelope = JSON.parse(response.body) as ApiEnvelope<ImportResult>
    const count = envelope.data.imported_count
    return {
      importedCount: count,
      message: events.length > 0 ? `已读取系统日历并导入 ${count} 条日程` : `系统日历暂无可读事件，已导入 ${count} 条演示日程`
    }
  }

  async writeEventToSystemCalendarDemo(title: string): Promise<SystemCalendarSyncResult> {
    const calendar = await this.defaultCalendar()
    if (calendar === null) {
      return {
        importedCount: 0,
        message: '没有系统日历权限'
      }
    }
    const start = new Date()
    start.setHours(start.getHours() + 1, 0, 0, 0)
    const event: calendarManager.Event = {
      title: title,
      type: calendarManager.EventType.NORMAL,
      startTime: start.getTime(),
      endTime: start.getTime() + 60 * 60000,
      description: '由迹点同步到系统日历'
    }
    await calendar.addEvent(event)
    return {
      importedCount: 1,
      message: `已同步到系统日历：${title}`
    }
  }
}

export const systemCalendarBridge = new SystemCalendarBridge()
