import { router } from '@kit.ArkUI'
import { backendApi } from '../data/api/BackendApi'
import { sessionStore } from '../data/session/SessionStore'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface ManageScheduleParams {
  date?: string
}

interface BackendEvent {
  id: number
  user_id: number
  title: string
  start_time: string
  end_time: string
  type?: string
  source?: string
  reminder_minutes?: number[]
  rrule?: string
  sync_status?: string
  system_calendar_event_id?: string
}

@Entry
@Component
struct ManageSchedulePage {
  @State date: string = '2026-06-04'
  @State editingId: number = 0
  @State title: string = 'Team daily sync'
  @State startTime: string = '2026-06-04 22:00'
  @State endTime: string = '2026-06-04 22:10'
  @State reminderMinutes: string = '10'
  @State repeatRule: string = ''
  @State events: BackendEvent[] = []
  @State statusText: string = 'Load schedules to manage'

  aboutToAppear(): void {
    const params = router.getParams() as ManageScheduleParams
    if (params && params.date) {
      this.date = params.date
      this.startTime = `${params.date} 22:00`
      this.endTime = `${params.date} 22:10`
    }
    this.loadEvents()
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private normalizeTime(value: string): string {
    if (value.length === 16) {
      return `${value}:00`
    }
    return value
  }

  private loadEvents(): void {
    this.statusText = 'Loading schedules...'
    backendApi.getEvents(sessionStore.currentUserId(), this.date).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<BackendEvent[]>
      this.events = envelope.data
      this.statusText = `${this.events.length} schedule(s) on ${this.date}`
    }).catch((error: Error) => {
      this.statusText = `Load failed: ${error.message}`
    })
  }

  private pickEvent(item: BackendEvent): void {
    this.editingId = item.id
    this.title = item.title
    this.startTime = item.start_time.substring(0, 16)
    this.endTime = item.end_time.substring(0, 16)
    this.reminderMinutes = item.reminder_minutes && item.reminder_minutes.length > 0 ? String(item.reminder_minutes[0]) : '10'
    this.repeatRule = item.rrule ? item.rrule : ''
    this.date = item.start_time.substring(0, 10)
    this.statusText = `Editing #${item.id}`
  }

  private saveEvent(): void {
    if (this.editingId === 0) {
      this.statusText = 'Choose a schedule first'
      return
    }
    this.statusText = 'Saving changes...'
    backendApi.updateEvent(this.editingId, {
      title: this.title,
      start_time: this.normalizeTime(this.startTime),
      end_time: this.normalizeTime(this.endTime),
      reminder_minutes: [Number(this.reminderMinutes || 10)],
      rrule: this.repeatRule,
      timezone: 'Asia/Shanghai'
    }).then(() => {
      this.statusText = 'Schedule updated'
      this.loadEvents()
    }).catch((error: Error) => {
      this.statusText = `Update failed: ${error.message}`
    })
  }

  private createEvent(): void {
    this.statusText = 'Creating schedule...'
    backendApi.createEvent({
      user_id: sessionStore.currentUserId(),
      title: this.title,
      start_time: this.normalizeTime(this.startTime),
      end_time: this.normalizeTime(this.endTime),
      reminder_minutes: [Number(this.reminderMinutes || 10)],
      rrule: this.repeatRule,
      timezone: 'Asia/Shanghai',
      sync_status: 'pending',
      type: 'normal',
      source: 'manual'
    }).then(() => {
      this.date = this.startTime.substring(0, 10)
      this.statusText = 'Schedule created'
      this.loadEvents()
    }).catch((error: Error) => {
      this.statusText = `Create failed: ${error.message}`
    })
  }

  private deleteEvent(id: number): void {
    this.statusText = 'Deleting schedule...'
    backendApi.deleteEvent(id).then(() => {
      if (this.editingId === id) {
        this.editingId = 0
      }
      this.statusText = 'Schedule deleted'
      this.loadEvents()
    }).catch((error: Error) => {
      this.statusText = `Delete failed: ${error.message}`
    })
  }

  @Builder
  private Field(label: string, value: string, onChanged: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
      TextInput({ text: value })
        .height(44)
        .margin({ top: 8 })
        .backgroundColor('#F8FBFA')
        .border({ width: 1, color: '#DCE8E5' })
        .borderRadius(10)
        .onChange(onChanged)
    }
    .margin({ bottom: 14 })
  }

  build() {
    Column() {
      Row() {
        Text('<')
          .fontSize(28)
          .fontColor('#111111')
          .width(42)
          .onClick(() => {
            this.goHome()
          })
        Text('Manage Schedules')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
        Text('Refresh')
          .fontSize(14)
          .fontColor('#5E908D')
          .onClick(() => {
            this.loadEvents()
          })
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Scroll() {
        Column() {
          Column() {
            this.Field('Date', this.date, (value: string) => {
              this.date = value
            })
            Button('Load This Date')
              .width('100%')
              .height(42)
              .backgroundColor('#6CA6A3')
              .borderRadius(12)
              .onClick(() => {
                this.loadEvents()
              })
          }
          .padding(18)
          .margin({ left: 28, right: 28, bottom: 14 })
          .borderRadius(18)
          .backgroundColor('#FFFFFF')

          Column() {
            Text(this.editingId === 0 ? 'Select a schedule to edit' : `Editing schedule #${this.editingId}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .margin({ bottom: 14 })
            this.Field('Title', this.title, (value: string) => {
              this.title = value
            })
            this.Field('Start time', this.startTime, (value: string) => {
              this.startTime = value
            })
            this.Field('End time', this.endTime, (value: string) => {
              this.endTime = value
            })
            this.Field('Reminder minutes', this.reminderMinutes, (value: string) => {
              this.reminderMinutes = value
            })
            this.Field('Repeat rule', this.repeatRule, (value: string) => {
              this.repeatRule = value
            })
            Button('Save Changes')
              .width('100%')
              .height(44)
              .backgroundColor('#A69BCB')
              .borderRadius(12)
              .onClick(() => {
                this.saveEvent()
              })
            Button('Create as New')
              .width('100%')
              .height(44)
              .margin({ top: 10 })
              .backgroundColor('#6CA6A3')
              .borderRadius(12)
              .onClick(() => {
                this.createEvent()
              })
          }
          .padding(18)
          .margin({ left: 28, right: 28, bottom: 14 })
          .borderRadius(18)
          .backgroundColor('#FFFFFF')

          Text(this.statusText)
            .fontSize(13)
            .fontColor(this.statusText.indexOf('failed') >= 0 ? '#B45309' : '#5E908D')
            .padding({ left: 28, right: 28, bottom: 10 })

          ForEach(this.events, (item: BackendEvent) => {
            Row() {
              Column() {
                Text(item.title)
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#111111')
                  .maxLines(2)
                Text(`${item.start_time.substring(11, 16)} - ${item.end_time.substring(11, 16)} · ${item.source ? item.source : 'manual'}`)
                  .fontSize(13)
                  .fontColor('#686F6D')
                  .margin({ top: 6 })
              }
              .layoutWeight(1)
              Button('Edit')
                .width(62)
                .height(36)
                .backgroundColor('#6CA6A3')
                .borderRadius(10)
                .onClick(() => {
                  this.pickEvent(item)
                })
              Button('Del')
                .width(58)
                .height(36)
                .margin({ left: 8 })
                .backgroundColor('#E99582')
                .borderRadius(10)
                .onClick(() => {
                  this.deleteEvent(item.id)
                })
            }
            .padding(14)
            .margin({ left: 28, right: 28, bottom: 10 })
            .borderRadius(12)
            .backgroundColor('#FFFFFF')
            .shadow({ radius: 7, color: '#10000000', offsetX: 0, offsetY: 3 })
          }, (item: BackendEvent) => String(item.id))
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}
