import { router } from '@kit.ArkUI'
import { backendApi } from '../data/api/BackendApi'
import { sessionStore } from '../data/session/SessionStore'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface ParsedSchedule {
  title: string
  start_time: string
  end_time: string
  source: string
  confidence: number
  location?: string
  need_user_confirm?: boolean
}

interface ImportResult {
  imported_count: number
}

@Entry
@Component
struct ImportSchedulePage {
  @State source: string = 'wechat_share'
  @State rawText: string = '2026-06-03 19:30-21:00 Library Hall A3 project meeting'
  @State parsedTitle: string = ''
  @State parsedStart: string = ''
  @State parsedEnd: string = ''
  @State parsedLocation: string = ''
  @State confidence: number = 0
  @State icsText: string = 'BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:demo-lecture\nSUMMARY:Imported lecture\nDTSTART:20260604T090000\nDTEND:20260604T103000\nEND:VEVENT\nEND:VCALENDAR'
  @State statusText: string = 'Ready'

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private parseShare(): void {
    this.statusText = 'AI is recognizing schedule content...'
    backendApi.parseIntake({
      user_id: sessionStore.currentUserId(),
      source: this.source,
      text: this.rawText,
      timezone: 'Asia/Shanghai'
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<ParsedSchedule>
      this.parsedTitle = envelope.data.title
      this.parsedStart = envelope.data.start_time
      this.parsedEnd = envelope.data.end_time
      this.parsedLocation = envelope.data.location ? envelope.data.location : ''
      this.confidence = envelope.data.confidence
      this.statusText = this.confidence < 0.8
        ? `Confidence ${Math.round(this.confidence * 100)}%, please adjust before confirm`
        : `Confidence ${Math.round(this.confidence * 100)}%`
    }).catch((error: Error) => {
      this.statusText = `Parse failed: ${error.message}`
    })
  }

  private confirmParsed(): void {
    if (this.parsedTitle.length === 0) {
      this.statusText = 'Parse content first'
      return
    }
    if (this.confidence > 0 && this.confidence < 0.8) {
      this.statusText = 'Low confidence result. Please adjust the title/time text, then parse again before confirm.'
      return
    }
    this.statusText = 'Adding recognized schedule...'
    backendApi.confirmIntake({
      user_id: sessionStore.currentUserId(),
      title: this.parsedTitle,
      start_time: this.parsedStart,
      end_time: this.parsedEnd,
      location: this.parsedLocation,
      confidence: this.confidence,
      reminder_minutes: [10],
      source: this.source
    }).then(() => {
      this.statusText = 'Schedule added'
    }).catch((error: Error) => {
      this.statusText = `Write failed: ${error.message}`
    })
  }

  private importIcs(): void {
    this.statusText = 'Importing ICS...'
    backendApi.importCalendar({
      user_id: sessionStore.currentUserId(),
      type: 'ics',
      ics_text: this.icsText
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<ImportResult>
      this.statusText = `Imported ${envelope.data.imported_count} event(s)`
    }).catch((error: Error) => {
      this.statusText = `Import failed: ${error.message}`
    })
  }

  private importSubscription(type: string): void {
    this.statusText = `Connecting ${type}...`
    backendApi.importCalendar({
      user_id: sessionStore.currentUserId(),
      type: type,
      url: `https://example.com/${type}/calendar`
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<ImportResult>
      this.statusText = `${type} connected, imported ${envelope.data.imported_count} sample event`
    }).catch((error: Error) => {
      this.statusText = `${type} failed: ${error.message}`
    })
  }

  private parseImageDemo(): void {
    this.statusText = 'Uploading screenshot OCR result to AI...'
    backendApi.parseIntakeImage({
      user_id: sessionStore.currentUserId(),
      source: 'screenshot',
      image_ocr_text: this.rawText,
      timezone: 'Asia/Shanghai'
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<ParsedSchedule>
      this.parsedTitle = envelope.data.title
      this.parsedStart = envelope.data.start_time
      this.parsedEnd = envelope.data.end_time
      this.parsedLocation = envelope.data.location ? envelope.data.location : ''
      this.confidence = envelope.data.confidence
      this.statusText = `Screenshot parsed, confidence ${Math.round(this.confidence * 100)}%`
    }).catch((error: Error) => {
      this.statusText = `Image parse failed: ${error.message}`
    })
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
        Text('AI Schedule Import')
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Scroll() {
        Column() {
          Column() {
            Text('Scan or Upload')
              .fontSize(30)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            Text('Schedule Source')
              .fontSize(30)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            Row() {
              Button('Camera')
                .layoutWeight(1)
                .height(54)
                .backgroundColor('#FFFFFF')
                .fontColor('#111111')
                .border({ width: 1, color: '#B9D4D1' })
                .borderRadius(12)
                .onClick(() => {
                  this.parseImageDemo()
                })
              Button('Document')
                .layoutWeight(1)
                .height(54)
                .margin({ left: 12 })
                .backgroundColor('#FFFFFF')
                .fontColor('#111111')
                .border({ width: 1, color: '#B9D4D1' })
                .borderRadius(12)
                .onClick(() => {
                  this.importIcs()
                })
            }
            .margin({ top: 28 })
          }
          .height(260)
          .justifyContent(FlexAlign.Center)
          .padding(22)
          .border({ width: 2, color: '#6CA6A3' })
          .borderRadius(18)
          .backgroundColor('#EAF6F2')

          Column() {
            Text('Recognition Input')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            TextInput({ text: this.source })
              .height(42)
              .margin({ top: 10 })
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .onChange((value: string) => {
                this.source = value
              })
            TextInput({ text: this.rawText })
              .height(86)
              .margin({ top: 10 })
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .onChange((value: string) => {
                this.rawText = value
              })
          }
          .padding(18)
          .margin({ top: 16 })
          .borderRadius(18)
          .backgroundColor('#FFFFFF')

          Column() {
            Text('AI Recognition Result')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .margin({ bottom: 16 })
            Column() {
              Text(this.parsedTitle.length > 0 ? this.parsedTitle : 'CS101 Guest Lecture')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#111111')
              Text(this.parsedStart.length > 0 ? `${this.parsedStart} - ${this.parsedEnd}` : 'Friday 2PM, Room 301')
                .fontSize(15)
                .fontColor('#111111')
                .margin({ top: 6 })
              Text(this.confidence > 0 ? `Confidence ${Math.round(this.confidence * 100)}%${this.confidence < 0.8 ? ' | Needs manual check' : ''}` : 'Waiting for AI')
                .fontSize(13)
                .fontColor(this.confidence > 0 && this.confidence < 0.8 ? '#B45309' : '#5E908D')
                .margin({ top: 8 })
            }
            .width('100%')
            .padding(16)
            .borderRadius(12)
            .backgroundColor('#FFFFFF')

            Row() {
              Button('Confirm')
                .layoutWeight(1)
                .height(46)
                .backgroundColor('#6CA6A3')
                .borderRadius(12)
                .onClick(() => {
                  this.confirmParsed()
                })
              Button('Adjust')
                .layoutWeight(1)
                .height(46)
                .margin({ left: 14 })
                .backgroundColor('#E99582')
                .borderRadius(12)
                .onClick(() => {
                  this.parseShare()
                })
            }
            .margin({ top: 18 })
          }
          .padding(20)
          .margin({ top: 16 })
          .borderRadius(18)
          .backgroundColor('#E8E1F4')

          Column() {
            Text('Calendar Connect')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            TextInput({ text: this.icsText })
              .height(92)
              .margin({ top: 10 })
              .backgroundColor('#FFFFFF')
              .borderRadius(10)
              .onChange((value: string) => {
                this.icsText = value
              })
            Row() {
              Button('URL')
                .layoutWeight(1)
                .height(38)
                .backgroundColor('#7BAAA7')
                .onClick(() => {
                  this.importSubscription('url')
                })
              Button('CalDAV')
                .layoutWeight(1)
                .height(38)
                .margin({ left: 8 })
                .backgroundColor('#A69BCB')
                .onClick(() => {
                  this.importSubscription('caldav')
                })
              Button('Exchange')
                .layoutWeight(1)
                .height(38)
                .margin({ left: 8 })
                .backgroundColor('#E99582')
                .onClick(() => {
                  this.importSubscription('exchange')
                })
            }
            .margin({ top: 12 })
          }
          .padding(18)
          .margin({ top: 16, bottom: 8 })
          .borderRadius(18)
          .backgroundColor('#FFFFFF')

          Text(this.statusText)
            .fontSize(13)
            .fontColor(this.statusText.indexOf('failed') >= 0 ? '#B45309' : '#5E908D')
            .margin({ bottom: 24 })
        }
        .padding({ left: 28, right: 28 })
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}
