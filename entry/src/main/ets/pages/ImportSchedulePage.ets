import { router } from '@kit.ArkUI'
import { backendApi } from '../data/api/BackendApi'
import { sessionStore } from '../data/session/SessionStore'
import { systemCalendarBridge } from '../data/system/SystemCalendarBridge'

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
  @State rawText: string = '2026-06-03 19:30-21:00 图书馆项目讨论'
  @State parsedTitle: string = ''
  @State parsedStart: string = ''
  @State parsedEnd: string = ''
  @State parsedLocation: string = ''
  @State confidence: number = 0
  @State icsText: string = 'BEGIN:VCALENDAR\nBEGIN:VEVENT\nUID:demo-lecture\nSUMMARY:课程讲座\nDTSTART:20260604T090000\nDTEND:20260604T103000\nEND:VEVENT\nEND:VCALENDAR'
  @State statusText: string = '准备识别'

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private parseShare(): void {
    this.statusText = '正在识别日程内容...'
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
        ? `置信度 ${Math.round(this.confidence * 100)}%，请调整后再确认`
        : `置信度 ${Math.round(this.confidence * 100)}%`
    }).catch((error: Error) => {
      this.statusText = `识别失败：${error.message}`
    })
  }

  private confirmParsed(): void {
    if (this.parsedTitle.length === 0) {
      this.statusText = '请先识别内容'
      return
    }
    if (this.confidence > 0 && this.confidence < 0.8) {
      this.statusText = '识别置信度较低，请调整标题或时间后再确认。'
      return
    }
    this.statusText = '正在添加识别出的日程...'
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
      this.statusText = '日程已添加'
    }).catch((error: Error) => {
      this.statusText = `写入失败： ${error.message}`
    })
  }

  private importIcs(): void {
    this.statusText = '正在导入 ICS...'
    backendApi.importCalendar({
      user_id: sessionStore.currentUserId(),
      type: 'ics',
      ics_text: this.icsText
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<ImportResult>
      this.statusText = `已导入 ${envelope.data.imported_count} 条日程`
    }).catch((error: Error) => {
      this.statusText = `导入失败：${error.message}`
    })
  }

  private importSubscription(type: string): void {
    this.statusText = `正在连接 ${type}...`
    backendApi.importCalendar({
      user_id: sessionStore.currentUserId(),
      type: type,
      url: `https://example.com/${type}/calendar`
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<ImportResult>
      this.statusText = `${type} 已连接，导入 ${envelope.data.imported_count} 条示例日程`
    }).catch((error: Error) => {
      this.statusText = `${type} 连接失败：${error.message}`
    })
  }

  private syncSystemCalendar(): void {
    this.statusText = '正在读取系统日历...'
    systemCalendarBridge.syncSystemCalendarToBackend()
      .then((result) => {
        this.statusText = result.message
      })
      .catch((error: Error) => {
        this.statusText = `系统日历接入失败：${error.message}`
      })
  }

  private parseImageDemo(): void {
    this.source = 'screenshot'
    this.rawText = '截图内容：2026-06-03 19:30-21:00 图书馆项目讨论，地点：图书馆二层'
    this.statusText = '正在上传截图识别结果...'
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
      this.statusText = `截图已识别，置信度 ${Math.round(this.confidence * 100)}%`
    }).catch((error: Error) => {
      this.statusText = `图片识别失败：${error.message}`
    })
  }

  private parseEmailDemo(): void {
    this.source = 'email'
    this.rawText = '邮件主题：项目评审会议。时间：2026-06-04 15:00-16:00，地点：线上会议室。请准时参加。'
    this.parseShare()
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
        Text('智能日程导入')
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Scroll() {
        Column() {
          Column() {
            Text('选择导入来源')
              .fontSize(30)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            Text('截图、邮件、系统日历都可演示')
              .fontSize(15)
              .fontColor('#686F6D')
              .margin({ top: 8 })
            Row() {
              Button('截图识别')
                .layoutWeight(1)
                .height(54)
                .backgroundColor('#FFFFFF')
                .fontColor('#111111')
                .border({ width: 1, color: '#B9D4D1' })
                .borderRadius(12)
                .onClick(() => {
                  this.parseImageDemo()
                })
              Button('邮件识别')
                .layoutWeight(1)
                .height(54)
                .margin({ left: 12 })
                .backgroundColor('#FFFFFF')
                .fontColor('#111111')
                .border({ width: 1, color: '#B9D4D1' })
                .borderRadius(12)
                .onClick(() => {
                  this.parseEmailDemo()
                })
            }
            .margin({ top: 24 })

            Row() {
              Button('系统日历')
                .layoutWeight(1)
                .height(46)
                .backgroundColor('#6CA6A3')
                .borderRadius(12)
                .onClick(() => {
                  this.syncSystemCalendar()
                })
              Button('订阅导入')
                .layoutWeight(1)
                .height(46)
                .margin({ left: 12 })
                .backgroundColor('#A69BCB')
                .borderRadius(12)
                .onClick(() => {
                  this.importSubscription('caldav')
                })
            }
            .margin({ top: 12 })
          }
          .height(290)
          .justifyContent(FlexAlign.Center)
          .padding(22)
          .border({ width: 2, color: '#6CA6A3' })
          .borderRadius(18)
          .backgroundColor('#EAF6F2')

          Column() {
            Text('识别输入 / 演示内容')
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
            Text('智能识别结果')
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .margin({ bottom: 16 })
            Column() {
              Text(this.parsedTitle.length > 0 ? this.parsedTitle : '课程讲座')
                .fontSize(18)
                .fontWeight(FontWeight.Bold)
                .fontColor('#111111')
              Text(this.parsedStart.length > 0 ? `${this.parsedStart} - ${this.parsedEnd}` : '周五 14:00，301教室')
                .fontSize(15)
                .fontColor('#111111')
                .margin({ top: 6 })
              Text(this.confidence > 0 ? `置信度 ${Math.round(this.confidence * 100)}%${this.confidence < 0.8 ? ' | 需要人工确认' : ''}` : '等待识别')
                .fontSize(13)
                .fontColor(this.confidence > 0 && this.confidence < 0.8 ? '#B45309' : '#5E908D')
                .margin({ top: 8 })
            }
            .width('100%')
            .padding(16)
            .borderRadius(12)
            .backgroundColor('#FFFFFF')

            Row() {
              Button('确认')
                .layoutWeight(1)
                .height(46)
                .backgroundColor('#6CA6A3')
                .borderRadius(12)
                .onClick(() => {
                  this.confirmParsed()
                })
              Button('调整')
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
            Text('更多连接方式')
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
              Button('链接')
                .layoutWeight(1)
                .height(38)
                .backgroundColor('#7BAAA7')
                .onClick(() => {
                  this.importSubscription('url')
                })
              Button('订阅')
                .layoutWeight(1)
                .height(38)
                .margin({ left: 8 })
                .backgroundColor('#A69BCB')
                .onClick(() => {
                  this.importSubscription('caldav')
                })
              Button('邮箱')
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
            .fontColor(this.statusText.indexOf('失败') >= 0 ? '#B45309' : '#5E908D')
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

