import { demoCalendarEvents, demoUser } from '../mock-data'
import { ScheduleCard } from '../components/ScheduleCard'
import { WeekCalendarBar } from '../components/WeekCalendarBar'
@Entry
@Component
struct HomePage {
  @State selectedDate: string = '2026-05-24'
  private weekDates = [
    { label: '23', date: '2026-05-23', weekday: 'Fri' },
    { label: '24', date: '2026-05-24', weekday: 'Sat' },
    { label: '25', date: '2026-05-25', weekday: 'Sun' },
    { label: '26', date: '2026-05-26', weekday: 'Mon' },
    { label: '27', date: '2026-05-27', weekday: 'Tue' },
    { label: '28', date: '2026-05-28', weekday: 'Wed' },
    { label: '29', date: '2026-05-29', weekday: 'Thu' },
  ]
  build() {
    Column() {
      Row() {
        Column() {
          Text('迹点')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1D2433')
          Text(`${demoUser.nickname} 的今日计划`)
            .fontSize(13)
            .fontColor('#7A7F87')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
      }
      .padding({ left: 16, right: 16, top: 20, bottom: 8 })
      WeekCalendarBar({
        selectedDate: this.selectedDate,
        dates: this.weekDates,
        onDateSelect: (date: string) => {
          this.selectedDate = date
        }
      })
      Row() {
        Column() {
          Text('今日概览')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1D2433')
          Text('1 个普通日程 · 1 个 AI 子任务')
            .fontSize(12)
            .fontColor('#7A7F87')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        Text('新增')
          .fontSize(14)
          .fontColor('#2F6BFF')
      }
      .padding({ left: 16, right: 16, top: 8, bottom: 12 })
      ScheduleCard({
        title: '完成 AI 拆解结果确认页',
        timeRange: '20:00 - 21:30',
        tag: '子任务',
        accent: '#2F6BFF'
      })
      ScheduleCard({
        title: '三人每日同步',
        timeRange: '22:00 - 22:10',
        tag: '普通日程',
        accent: '#16A34A'
      })
      Column() {
        Text('相关事件')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1D2433')
          .margin({ bottom: 8 })
        ForEach(demoCalendarEvents, (item) => {
          Text(item.title)
            .fontSize(14)
            .fontColor('#1D2433')
            .margin({ bottom: 6 })
        }, (item) => item.id)
      }
      .padding(16)
      .margin({ left: 16, right: 16, top: 8 })
      .borderRadius(12)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 6, color: '#12000000', offsetX: 0, offsetY: 2 })
      Blank()
        .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F8FC')
  }
}