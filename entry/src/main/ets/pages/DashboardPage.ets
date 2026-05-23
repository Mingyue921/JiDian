import { router } from '@kit.ArkUI'
import { ProgressCard } from '../components/ProgressCard'
import { SubmissionChecklist } from '../components/SubmissionChecklist'
import { TimelineView } from '../components/TimelineView'
import { TodayRecommendationCard } from '../components/TodayRecommendationCard'
import { demoLongEvents, demoSubtasks, projectBrief, submissionItems } from '../data/mock/MockData'

@Entry
@Component
struct DashboardPage {
  build() {
    Column() {
      Row() {
        Text('比赛看板')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1D2433')
          .layoutWeight(1)
        Text('返回')
          .fontSize(14)
          .fontColor('#2F6BFF')
          .onClick(() => {
            router.back()
          })
      }
      .padding({ left: 16, right: 16, top: 20, bottom: 12 })

      Scroll() {
        Column() {
          ProgressCard({
            title: demoLongEvents[0].title,
            progress: demoLongEvents[0].progress,
            deadline: '2026-06-07',
            statusText: 'A3 初赛材料推进中，系统文档和演示材料存在截止风险'
          })
          .margin({ left: 16, right: 16, bottom: 12 })

          Column() {
            Text(projectBrief.topicTitle)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1D2433')
              .maxLines(2)
            Text(`初赛截止 ${projectBrief.preliminaryDeadline} · 决赛拟定 ${projectBrief.finalDate}`)
              .fontSize(12)
              .fontColor('#B45309')
              .margin({ top: 8 })
            Text(projectBrief.pitch)
              .fontSize(12)
              .fontColor('#7A7F87')
              .maxLines(2)
              .margin({ top: 8 })
          }
          .padding(16)
          .margin({ left: 16, right: 16, bottom: 12 })
          .borderRadius(12)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 6, color: '#12000000', offsetX: 0, offsetY: 2 })

          TodayRecommendationCard({
            title: '优先补齐系统设计概要说明书',
            timeRange: '20:00 - 21:30',
            reason: 'A 类作品必须提交源代码、数据、概要设计和详细设计，文档风险会影响初赛完整度。'
          })
          .margin({ left: 16, right: 16, bottom: 12 })

          Column() {
            Text('A 类提交材料')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1D2433')
              .margin({ bottom: 8 })
            SubmissionChecklist({ items: submissionItems })
          }
          .padding(16)
          .margin({ left: 16, right: 16, bottom: 12 })
          .borderRadius(12)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 6, color: '#12000000', offsetX: 0, offsetY: 2 })

          Column() {
            Text('进度时间轴')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1D2433')
              .margin({ bottom: 12 })
            TimelineView({ items: demoSubtasks })
          }
          .padding(16)
          .margin({ left: 16, right: 16, bottom: 12 })
          .borderRadius(12)
          .backgroundColor('#FFFFFF')
          .shadow({ radius: 6, color: '#12000000', offsetX: 0, offsetY: 2 })

          Column() {
            Text('预警')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1D2433')
            Text('初赛要求 2026-06-07 24:00 前提交，建议 6 月 6 日固定演示版本，只修阻塞问题。')
              .fontSize(13)
              .fontColor('#B45309')
              .margin({ top: 8 })
          }
          .padding(16)
          .margin({ left: 16, right: 16, bottom: 20 })
          .borderRadius(12)
          .backgroundColor('#FFF7ED')
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F8FC')
  }
}
