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
  @State statusText: string = '智能拆解已准备'

  aboutToAppear(): void {
    this.loadAiResult()
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private loadAiResult(): void {
    this.statusText = '正在根据截止时间和材料生成子任务'
    backendApi.aiDecompose({
      user_id: sessionStore.currentUserId(),
      title: '作品材料提交',
      deadline: '2026-06-07 24:00',
      materialText: demoMaterialText,
      dailyAvailableMinutes: 120
    }).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<AiDecomposeData>
      this.items = envelope.data.subtasks
      this.statusText = `已生成 ${this.items.length} 个子任务`
    }).catch((error: Error) => {
      this.statusText = `智能拆解失败： ${error.message}`
    })
  }

  private async confirmCreate(): Promise<void> {
    if (this.items.length === 0) {
      this.statusText = '暂无可创建的子任务'
      return
    }
    try {
      this.statusText = '正在写入智能子任务...'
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
      this.statusText = '智能子任务已创建'
      router.pushUrl({ url: 'pages/LongEventDetailPage' })
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error)
      this.statusText = `写入失败： ${message}`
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
        Text('智能子任务计划')
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
        Text('刷新')
          .fontSize(14)
          .fontColor('#5E908D')
          .onClick(() => {
            this.loadAiResult()
          })
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Column() {
        Text('智能助手')
          .fontSize(18)
          .fontColor('#FFFFFF')
        Text('根据需求生成的执行计划')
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
                Text('智能')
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
                  Text(`${item.due_date} · ${item.estimated_duration} 分钟`)
                    .fontSize(13)
                    .fontColor('#686F6D')
                    .margin({ top: 6 })
                }
                .layoutWeight(1)
                .margin({ left: 12 })
              }
              Text(item.reason ? item.reason : '系统根据截止时间、材料范围和可用时间安排了这个任务。')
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

      Button('确认创建')
        .width('86%')
        .height(48)
        .margin({ bottom: 10 })
        .backgroundColor('#6CA6A3')
        .borderRadius(14)
        .onClick(() => {
          this.confirmCreate()
        })
      Button('查看目标详情')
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

