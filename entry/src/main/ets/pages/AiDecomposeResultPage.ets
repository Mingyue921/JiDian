import { router } from '@kit.ArkUI'
import { ApiResponse } from '../data/api/ApiClient'
import { backendApi } from '../data/api/BackendApi'
import { demoMaterialText } from '../data/mock/MockData'
import { sessionStore } from '../data/session/SessionStore'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface AiSubtask {
  title: string
  due_date: string
  estimated_duration: number
  reason?: string
}

interface AiDecomposeData {
  subtasks: AiSubtask[]
}

@Entry
@Component
struct AiDecomposeResultPage {
  @State items: AiSubtask[] = []
  @State statusText: string = 'AI planning is ready'

  aboutToAppear(): void {
    this.loadAiResult()
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private loadAiResult(): void {
    this.statusText = 'AI is generating sub-tasks from DDL and materials'
    backendApi.aiDecompose({
      user_id: sessionStore.currentUserId(),
      title: 'A3 Preliminary Submission',
      deadline: '2026-06-07 24:00',
      materialText: demoMaterialText,
      dailyAvailableMinutes: 120
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<AiDecomposeData>
      this.items = envelope.data.subtasks
      this.statusText = `Generated ${this.items.length} sub-tasks`
    }).catch((error: Error) => {
      this.statusText = `AI planning failed: ${error.message}`
    })
  }

  private async confirmCreate(): Promise<void> {
    if (this.items.length === 0) {
      this.statusText = 'No sub-task to create'
      return
    }
    try {
      this.statusText = 'Writing AI sub-tasks...'
      const writes: Promise<ApiResponse>[] = []
      this.items.forEach((item: AiSubtask) => {
        writes.push(backendApi.createSubTask({
          long_term_event_id: 1,
          title: item.title,
          due_date: item.due_date,
          estimated_duration: item.estimated_duration,
          completed: false,
          source: 'ai'
        }))
      })
      await Promise.all(writes)
      this.statusText = 'AI sub-tasks created'
      router.pushUrl({ url: 'pages/LongEventDetailPage' })
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error)
      this.statusText = `Write failed: ${message}`
    }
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
        Text('AI Sub-task Plan')
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
        Text('Refresh')
          .fontSize(14)
          .fontColor('#5E908D')
          .onClick(() => {
            this.loadAiResult()
          })
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Column() {
        Text('AI Assistant')
          .fontSize(18)
          .fontColor('#FFFFFF')
        Text('Structured plan from requirements')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .margin({ top: 8 })
        Text(this.statusText)
          .fontSize(13)
          .fontColor('#F8FFFF')
          .margin({ top: 10 })
      }
      .padding(22)
      .margin({ left: 28, right: 28, bottom: 16 })
      .borderRadius(18)
      .backgroundColor('#6CA6A3')

      Scroll() {
        Column() {
          ForEach(this.items, (item: AiSubtask) => {
            Column() {
              Row() {
                Text('AI')
                  .fontSize(12)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#6CA6A3')
                  .width(34)
                  .height(34)
                  .textAlign(TextAlign.Center)
                  .borderRadius(17)
                  .backgroundColor('#EEF8F4')
                Column() {
                  Text(item.title)
                    .fontSize(17)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#111111')
                    .maxLines(2)
                  Text(`${item.due_date} · ${item.estimated_duration} mins`)
                    .fontSize(13)
                    .fontColor('#686F6D')
                    .margin({ top: 6 })
                }
                .layoutWeight(1)
                .margin({ left: 12 })
              }
              Text(item.reason ? item.reason : 'AI arranged this task based on DDL, material scope, and available time.')
                .fontSize(13)
                .fontColor('#686F6D')
                .lineHeight(19)
                .margin({ top: 12 })
            }
            .padding(16)
            .margin({ left: 28, right: 28, bottom: 12 })
            .borderRadius(12)
            .backgroundColor('#FFFFFF')
            .shadow({ radius: 8, color: '#12000000', offsetX: 0, offsetY: 4 })
          }, (item: AiSubtask) => item.title)
        }
      }
      .layoutWeight(1)

      Button('Confirm Create')
        .width('86%')
        .height(48)
        .margin({ bottom: 10 })
        .backgroundColor('#6CA6A3')
        .borderRadius(14)
        .onClick(() => {
          this.confirmCreate()
        })
      Button('View Goal Detail')
        .width('86%')
        .height(44)
        .margin({ bottom: 18 })
        .backgroundColor('#A69BCB')
        .borderRadius(14)
        .onClick(() => {
          router.pushUrl({ url: 'pages/LongEventDetailPage' })
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}
