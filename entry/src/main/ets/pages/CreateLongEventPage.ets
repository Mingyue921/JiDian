import { router } from '@kit.ArkUI'
import { backendApi } from '../data/api/BackendApi'
import { ApiResponse } from '../data/api/ApiClient'
import { demoMaterialText } from '../data/mock/MockData'
import { sessionStore } from '../data/session/SessionStore'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface LongEventResponse {
  id: number
}

interface AiSubtask {
  title: string
  due_date: string
  estimated_duration: number
}

interface AiDecomposeData {
  subtasks: AiSubtask[]
}

@Entry
@Component
struct CreateLongEventPage {
  @State title: string = 'A3 Preliminary Submission'
  @State deadline: string = '2026-06-07 24:00'
  @State dailyMinutes: string = '120'
  @State materialText: string = demoMaterialText
  @State saveStatus: string = 'Ready to create'

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private async createAndDecompose(): Promise<void> {
    try {
      this.saveStatus = 'Creating long-term goal...'
      const longEventResponse = await backendApi.createLongTermEvent({
        user_id: sessionStore.currentUserId(),
        title: this.title,
        description: this.materialText,
        final_ddl: this.deadline.substring(0, 10)
      })
      const longEventEnvelope = JSON.parse(longEventResponse.body) as ApiEnvelope<LongEventResponse>
      const longEventId = longEventEnvelope.data.id

      this.saveStatus = 'AI is planning sub-tasks...'
      const aiResponse = await backendApi.aiDecompose({
        user_id: sessionStore.currentUserId(),
        title: this.title,
        deadline: this.deadline,
        materialText: this.materialText,
        dailyAvailableMinutes: Number(this.dailyMinutes)
      })
      const aiEnvelope = JSON.parse(aiResponse.body) as ApiEnvelope<AiDecomposeData>

      this.saveStatus = 'Writing sub-tasks...'
      const writes: Promise<ApiResponse>[] = []
      aiEnvelope.data.subtasks.forEach((item: AiSubtask) => {
        writes.push(backendApi.createSubTask({
          long_term_event_id: longEventId,
          title: item.title,
          due_date: item.due_date,
          estimated_duration: item.estimated_duration,
          completed: false,
          source: 'ai'
        }))
      })
      await Promise.all(writes)
      this.saveStatus = `Created ${aiEnvelope.data.subtasks.length} AI sub-tasks`
      router.pushUrl({
        url: 'pages/LongEventDetailPage',
        params: { longEventId: longEventId }
      })
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error)
      this.saveStatus = `Create failed: ${message}`
    }
  }

  @Builder
  private Header() {
    Row() {
      Text('<')
        .fontSize(28)
        .fontColor('#111111')
        .width(42)
        .onClick(() => {
          this.goHome()
        })
      Text('Create Custom Goal')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .layoutWeight(1)
    }
    .padding({ left: 24, right: 24, top: 30, bottom: 14 })
  }

  @Builder
  private Field(label: string, value: string, heightValue: number, onChanged: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
      TextInput({ text: value })
        .height(heightValue)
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
      this.Header()
      Scroll() {
        Column() {
          Column() {
            Text('Major goal')
              .fontSize(17)
              .fontColor('#FFFFFF')
            Text(this.title)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .maxLines(2)
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(22)
          .margin({ bottom: 16 })
          .borderRadius(18)
          .backgroundColor('#6CA6A3')

          Column() {
            this.Field('Goal name', this.title, 46, (value: string) => {
              this.title = value
            })
            this.Field('Final DDL', this.deadline, 46, (value: string) => {
              this.deadline = value
            })
            this.Field('Daily available minutes', this.dailyMinutes, 46, (value: string) => {
              this.dailyMinutes = value
            })
            this.Field('Requirement material', this.materialText, 126, (value: string) => {
              this.materialText = value
            })
          }
          .padding(18)
          .borderRadius(18)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 10, color: '#12000000', offsetX: 0, offsetY: 5 })

          Button('Create and AI Plan')
            .width('100%')
            .height(48)
            .margin({ top: 18 })
            .backgroundColor('#6CA6A3')
            .borderRadius(14)
            .onClick(() => {
              this.createAndDecompose()
            })

          Text(this.saveStatus)
            .fontSize(13)
            .fontColor(this.saveStatus.indexOf('failed') >= 0 ? '#B45309' : '#5E908D')
            .margin({ top: 12, bottom: 22 })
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
