import { router } from '@kit.ArkUI'
import { ProgressCard } from '../components/ProgressCard'
import { TimelineView } from '../components/TimelineView'
import { TodayRecommendationCard } from '../components/TodayRecommendationCard'
import { backendApi } from '../data/api/BackendApi'
import { Subtask } from '../data/model/Models'
import { demoLongEvents, demoSubtasks } from '../data/mock/MockData'
import { sessionStore } from '../data/session/SessionStore'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface DashboardLongEvent {
  id: number
  title: string
  final_ddl: string
  progress: number
}

interface DashboardSubtask {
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

interface TodayRecommendation {
  subtask_id: number
  title: string
  start_time: string
  end_time: string
  reason: string
}

interface DdlWarning {
  title: string
  final_ddl: string
  progress: number
  message: string
}

interface DailyReport {
  summary: string
  suggestion: string
}

interface DashboardData {
  long_events: DashboardLongEvent[]
  pending_subtasks: DashboardSubtask[]
  today_recommendation?: TodayRecommendation
  ddl_warnings: DdlWarning[]
  daily_report: DailyReport
}

@Entry
@Component
struct DashboardPage {
  @State title: string = demoLongEvents[0].title
  @State progress: number = demoLongEvents[0].progress
  @State deadline: string = '2026-06-07'
  @State statusText: string = '正在加载看板'
  @State recommendation标题: string = '智能推荐：当前空闲45分钟'
  @State recommendationTime: string = '20:00 - 20:45'
  @State recommendationReason: string = '建议先复核接口方案，再进入最终整理。'
  @State timelineItems: Subtask[] = demoSubtasks
  @State reportText: string = '每日报告加载中'
  @State warningText: string = '暂无截止提醒'

  aboutToAppear(): void {
    this.loadDashboard()
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private today(): string {
    return '2026-06-04'
  }

  private loadDashboard(): void {
    backendApi.getDashboard(sessionStore.currentUserId(), this.today()).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<DashboardData>
      const data = envelope.data
      if (data.long_events.length > 0) {
        this.title = data.long_events[0].title
        this.progress = data.long_events[0].progress
        this.deadline = data.long_events[0].final_ddl
      }
      this.timelineItems = data.pending_subtasks.map((item: DashboardSubtask): Subtask => {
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
      if (data.today_recommendation) {
        this.recommendation标题 = data.today_recommendation.title
        this.recommendationTime = `${data.today_recommendation.start_time.substring(11, 16)} - ${data.today_recommendation.end_time.substring(11, 16)}`
        this.recommendationReason = data.today_recommendation.reason
      }
      if (data.ddl_warnings.length > 0) {
        this.warningText = data.ddl_warnings[0].message
      }
      this.reportText = `${data.daily_report.summary} ${data.daily_report.suggestion}`
      this.statusText = '看板已同步'
    }).catch((error: Error) => {
      this.statusText = `看板同步失败： ${error.message}`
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
        Text('迹点目标看板')
          .fontSize(23)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
        Text('刷新')
          .fontSize(14)
          .fontColor('#5E908D')
          .onClick(() => {
            this.loadDashboard()
          })
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 14 })

      Scroll() {
        Column() {
          Column() {
            Text('主要目标')
              .fontSize(21)
              .fontColor('#111111')
            Text(this.title)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .maxLines(2)
              .margin({ top: 8 })
          }
          .width('100%')
          .padding(22)
          .borderRadius(18)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 14, color: '#1A000000', offsetX: 0, offsetY: 8 })

          ProgressCard({
            title: this.title,
            progress: this.progress,
            deadline: this.deadline,
            statusText: this.statusText
          })
          .margin({ top: 16, bottom: 16 })

          TodayRecommendationCard({
            title: this.recommendation标题,
            timeRange: this.recommendationTime,
            reason: this.recommendationReason
          })
          .margin({ bottom: 16 })

          Column() {
            Text('每日报告')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            Text(this.reportText)
              .fontSize(14)
              .fontColor('#686F6D')
              .lineHeight(20)
              .margin({ top: 8 })
          }
          .padding(18)
          .margin({ bottom: 16 })
          .borderRadius(18)
          .backgroundColor('#FFFFFF')

          Column() {
            Text('进度时间线')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .margin({ bottom: 12 })
            TimelineView({ items: this.timelineItems })
          }
          .padding(18)
          .margin({ bottom: 16 })
          .borderRadius(18)
          .backgroundColor('#FFFFFF')

          Column() {
            Text('截止提醒')
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            Text(this.warningText)
              .fontSize(14)
              .fontColor('#B45309')
              .lineHeight(20)
              .margin({ top: 8 })
          }
          .padding(18)
          .margin({ bottom: 24 })
          .borderRadius(18)
          .backgroundColor('#F5D8C8')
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

