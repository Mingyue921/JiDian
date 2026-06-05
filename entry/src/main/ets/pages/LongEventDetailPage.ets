import { router } from '@kit.ArkUI'
import { ProgressCard } from '../components/ProgressCard'
import { SubtaskCheckItem } from '../components/SubtaskCheckItem'
import { backendApi } from '../data/api/BackendApi'
import { Subtask } from '../data/model/Models'
import { demoLongEvents, demoSubtasks } from '../data/mock/MockData'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface DetailParams {
  longEventId?: number
}

interface BackendSubTask {
  id: number
  long_term_event_id: number
  title: string
  due_date: string
  estimated_duration: number
  completed?: boolean
  is_completed?: number
  recommended_start_time?: string
  recommended_end_time?: string
}

interface BackendLongEvent {
  id: number
  user_id: number
  title: string
  description: string
  final_ddl: string
  status: string
}

interface LongEventDetailData {
  event: BackendLongEvent
  sub_tasks: BackendSubTask[]
  progress: number
  total_subtasks: number
  completed_subtasks: number
}

interface LongEventProgressData {
  total: number
  completed: string
  progress: number
}

@Entry
@Component
struct LongEventDetailPage {
  @State longEventId: number = 1
  @State eventTitle: string = demoLongEvents[0].title
  @State deadline: string = '2026-06-07'
  @State progressValue: number = 0
  @State subtasks: Subtask[] = demoSubtasks
  @State syncStatus: string = 'Local demo data'

  aboutToAppear(): void {
    const params = router.getParams() as DetailParams
    if (params && params.longEventId) {
      this.longEventId = params.longEventId
    }
    this.loadDetail()
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private mapSubtasks(items: BackendSubTask[]): Subtask[] {
    return items.map((item: BackendSubTask): Subtask => {
        return {
          id: String(item.id),
          longEventId: String(item.long_term_event_id),
          title: item.title,
          deadline: item.due_date,
          estimatedMinutes: item.estimated_duration,
          completed: item.completed === true || item.is_completed === 1,
          recommendedStartTime: item.recommended_start_time,
          recommendedEndTime: item.recommended_end_time
        }
      })
  }

  private loadDetail(): void {
    backendApi.getLongTermEventDetail(this.longEventId).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<LongEventDetailData>
      this.eventTitle = envelope.data.event.title
      this.deadline = envelope.data.event.final_ddl.substring(0, 10)
      this.progressValue = envelope.data.progress
      this.subtasks = this.mapSubtasks(envelope.data.sub_tasks)
      this.syncStatus = 'Detail synced from /long-term-events/{id}'
      this.loadProgress()
    }).catch((error: Error) => {
      this.syncStatus = `Detail sync failed: ${error.message}`
      this.loadSubtasksFallback()
    })
  }

  private loadProgress(): void {
    backendApi.getLongTermEventProgress(this.longEventId).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<LongEventProgressData>
      this.progressValue = envelope.data.progress
    }).catch(() => {
      this.progressValue = this.progress()
    })
  }

  private loadSubtasksFallback(): void {
    backendApi.getSubTasks(this.longEventId).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<BackendSubTask[]>
      if (envelope.data.length === 0) {
        this.syncStatus = 'No backend sub-tasks, showing demo data'
        return
      }
      this.subtasks = this.mapSubtasks(envelope.data)
      this.progressValue = this.progress()
      this.syncStatus = 'Sub-tasks synced'
    }).catch((error: Error) => {
      this.syncStatus = `Fallback sync failed: ${error.message}`
    })
  }

  private progress(): number {
    if (this.subtasks.length === 0) {
      return 0
    }
    let completedCount = 0
    this.subtasks.forEach((item: Subtask) => {
      if (item.completed) {
        completedCount++
      }
    })
    return Math.round(completedCount * 100 / this.subtasks.length)
  }

  private updateLocalCompleted(id: string, checked: boolean): void {
    this.subtasks = this.subtasks.map((item: Subtask) => {
      if (item.id === id) {
        return {
          id: item.id,
          longEventId: item.longEventId,
          title: item.title,
          deadline: item.deadline,
          estimatedMinutes: item.estimatedMinutes,
          completed: checked,
          recommendedStartTime: item.recommendedStartTime,
          recommendedEndTime: item.recommendedEndTime
        }
      }
      return item
    })
  }

  private updateCompleted(id: string, checked: boolean): void {
    this.updateLocalCompleted(id, checked)
    this.progressValue = this.progress()
    const numericId = Number(id)
    if (Number.isNaN(numericId)) {
      this.syncStatus = 'Demo task updated locally'
      return
    }
    backendApi.updateSubTask(numericId, { completed: checked }).then(() => {
      this.syncStatus = 'Sub-task synced to backend'
      this.loadProgress()
    }).catch((error: Error) => {
      this.syncStatus = `Sync failed: ${error.message}`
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
        Text('Goal Detail')
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
        Text('Board')
          .fontSize(14)
          .fontColor('#5E908D')
          .onClick(() => {
            router.pushUrl({ url: 'pages/DashboardPage' })
          })
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 14 })

      ProgressCard({
        title: this.eventTitle,
        progress: this.progressValue,
        deadline: this.deadline,
        statusText: this.syncStatus
      })
      .margin({ left: 28, right: 28, bottom: 16 })

      Column() {
        Text('Closed-loop Control')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
        Text('Checking a sub-task recalculates progress and syncs through PATCH /api/sub-tasks/:id.')
          .fontSize(13)
          .fontColor('#686F6D')
          .lineHeight(19)
          .margin({ top: 8 })
      }
      .padding(18)
      .margin({ left: 28, right: 28, bottom: 14 })
      .borderRadius(18)
      .backgroundColor('#FFFFFF')

      Text('Sub-tasks')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .padding({ left: 28, right: 28, bottom: 10 })

      Scroll() {
        Column() {
          ForEach(this.subtasks, (item: Subtask) => {
            SubtaskCheckItem({
              title: item.title,
              deadline: item.deadline.substring(0, 10),
              minutes: item.estimatedMinutes,
              completed: item.completed,
              onChecked: (checked: boolean) => {
                this.updateCompleted(item.id, checked)
              }
            })
          }, (item: Subtask) => item.id)
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}
