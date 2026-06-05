import { router } from '@kit.ArkUI'
import { backendApi } from '../data/api/BackendApi'
import { sessionStore } from '../data/session/SessionStore'

interface CreateEventParams {
  date?: string
}

@Entry
@Component
struct CreateEventPage {
  @State title: string = 'Team daily sync'
  @State startTime: string = '2026-06-04 22:00'
  @State endTime: string = '2026-06-04 22:10'
  @State reminderMinutes: string = '10'
  @State repeatRule: string = ''
  @State saveStatus: string = 'Ready to save'

  aboutToAppear(): void {
    const params = router.getParams() as CreateEventParams
    if (params && params.date) {
      this.startTime = `${params.date} 22:00`
      this.endTime = `${params.date} 22:10`
    }
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private saveEvent(): void {
    this.saveStatus = 'Saving schedule...'
    backendApi.createEvent({
      user_id: sessionStore.currentUserId(),
      title: this.title,
      start_time: `${this.startTime}:00`,
      end_time: `${this.endTime}:00`,
      timezone: 'Asia/Shanghai',
      reminder_minutes: [Number(this.reminderMinutes || 10)],
      rrule: this.repeatRule,
      sync_status: 'pending',
      source: 'manual'
    }).then(() => {
      this.saveStatus = 'Schedule saved'
    }).catch((error: Error) => {
      this.saveStatus = `Save failed: ${error.message}`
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
        .height(46)
        .margin({ top: 8 })
        .backgroundColor('#F8FBFA')
        .border({ width: 1, color: '#DCE8E5' })
        .borderRadius(10)
        .onChange(onChanged)
    }
    .margin({ bottom: 16 })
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
        Text('Create Schedule')
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Column() {
        Text('New calendar block')
          .fontSize(17)
          .fontColor('#FFFFFF')
        Text(this.title)
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .maxLines(2)
          .margin({ top: 8 })
      }
      .width('86%')
      .padding(22)
      .borderRadius(18)
      .backgroundColor('#6CA6A3')
      .shadow({ radius: 14, color: '#24000000', offsetX: 0, offsetY: 8 })

      Column() {
        this.Field('Schedule title', this.title, (value: string) => {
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
      }
      .padding(18)
      .margin({ left: 28, right: 28, top: 18 })
      .borderRadius(18)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 10, color: '#12000000', offsetX: 0, offsetY: 5 })

      Button('Save to Calendar')
        .width('86%')
        .height(48)
        .margin({ top: 18 })
        .backgroundColor('#6CA6A3')
        .borderRadius(14)
        .onClick(() => {
          this.saveEvent()
        })

      Text(this.saveStatus)
        .fontSize(13)
        .fontColor(this.saveStatus.indexOf('failed') >= 0 ? '#B45309' : '#5E908D')
        .margin({ top: 12 })

      Blank()
        .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}
