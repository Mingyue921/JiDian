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
  @State title: string = '每日同步'
  @State startTime: string = '2026-06-04 22:00'
  @State endTime: string = '2026-06-04 22:10'
  @State reminderMinutes: string = '10'
  @State repeatRule: string = ''
  @State events: BackendEvent[] = []
  @State statusText: string = '加载日程后管理'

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
    this.statusText = '正在加载日程...'
    backendApi.getEvents(sessionStore.currentUserId(), this.date).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<BackendEvent[]>
      this.events = envelope.data
      this.statusText = `${this.events.length} 条日程： ${this.date}`
    }).catch((error: Error) => {
      this.statusText = `加载失败： ${error.message}`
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
    this.statusText = `正在编辑 #${item.id}`
  }

  private saveEvent(): void {
    if (this.editingId === 0) {
      this.statusText = '请先选择一个日程'
      return
    }
    this.statusText = '正在保存修改...'
    backendApi.updateEvent(this.editingId, {
      title: this.title,
      start_time: this.normalizeTime(this.startTime),
      end_time: this.normalizeTime(this.endTime),
      reminder_minutes: [Number(this.reminderMinutes || 10)],
      rrule: this.repeatRule,
      timezone: 'Asia/Shanghai'
    }).then(() => {
      this.statusText = '日程已更新'
      this.loadEvents()
    }).catch((error: Error) => {
      this.statusText = `更新失败： ${error.message}`
    })
  }

  private createEvent(): void {
    this.statusText = '正在创建日程...'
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
      source: '手动'
    }).then(() => {
      this.date = this.startTime.substring(0, 10)
      this.statusText = '日程已创建'
      this.loadEvents()
    }).catch((error: Error) => {
      this.statusText = `创建失败： ${error.message}`
    })
  }

  private deleteEvent(id: number): void {
    this.statusText = '正在删除日程...'
    backendApi.deleteEvent(id).then(() => {
      if (this.editingId === id) {
        this.editingId = 0
      }
      this.statusText = '日程已删除'
      this.loadEvents()
    }).catch((error: Error) => {
      this.statusText = `删除失败： ${error.message}`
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
        Text('管理日程')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
        Text('刷新')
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
            this.Field('日期', this.date, (value: string) => {
              this.date = value
            })
            Button('加载该日期')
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
            Text(this.editingId === 0 ? '选择一个日程进行编辑' : `正在编辑日程 #${this.editingId}`)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .margin({ bottom: 14 })
            this.Field('标题', this.title, (value: string) => {
              this.title = value
            })
            this.Field('开始时间', this.startTime, (value: string) => {
              this.startTime = value
            })
            this.Field('结束时间', this.endTime, (value: string) => {
              this.endTime = value
            })
            this.Field('提前提醒分钟', this.reminderMinutes, (value: string) => {
              this.reminderMinutes = value
            })
            this.Field('重复规则', this.repeatRule, (value: string) => {
              this.repeatRule = value
            })
            Button('保存修改')
              .width('100%')
              .height(44)
              .backgroundColor('#A69BCB')
              .borderRadius(12)
              .onClick(() => {
                this.saveEvent()
              })
            Button('新建为日程')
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
            .fontColor(this.statusText.indexOf('失败') >= 0 ? '#B45309' : '#5E908D')
            .padding({ left: 28, right: 28, bottom: 10 })

          ForEach(this.events, (item: BackendEvent) => {
            Row() {
              Column() {
                Text(item.title)
                  .fontSize(17)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#111111')
                  .maxLines(2)
                Text(`${item.start_time.substring(11, 16)} - ${item.end_time.substring(11, 16)} · ${item.source ? item.source : '手动'}`)
                  .fontSize(13)
                  .fontColor('#686F6D')
                  .margin({ top: 6 })
              }
              .layoutWeight(1)
              Button('编辑')
                .width(62)
                .height(36)
                .backgroundColor('#6CA6A3')
                .borderRadius(10)
                .onClick(() => {
                  this.pickEvent(item)
                })
              Button('删')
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

