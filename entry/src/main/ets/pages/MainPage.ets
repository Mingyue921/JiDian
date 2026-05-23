import { router } from '@kit.ArkUI'
import { ScheduleCard } from '../components/ScheduleCard'
import { WeekCalendarBar } from '../components/WeekCalendarBar'
import { CalendarEvent } from '../data/model/Models'
import { demoCalendarEvents, demoUser, demoWeekDates, projectBrief } from '../data/mock/MockData'
@Entry
@Component
struct MainPage {
  @State selectedDate: string = '2026-05-24'
  private openPage(url: string): void {
    router.pushUrl({ url: url })
  }
  build() {
    Column() {
      Row() {
        Column() {
          Text('迹点')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#1D2433')
          Text(`${projectBrief.topicCode} · ${demoUser.nickname} 的今日计划`)
            .fontSize(13)
            .fontColor('#7A7F87')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        Button('看板')
          .fontSize(13)
          .height(34)
          .backgroundColor('#1D2433')
          .onClick(() => {
            this.openPage('pages/DashboardPage')
          })
      }
      .padding({ left: 16, right: 16, top: 20, bottom: 8 })
      WeekCalendarBar({
        selectedDate: this.selectedDate,
        dates: demoWeekDates,
        onDateSelect: (date: string) => {
          this.selectedDate = date
        }
      })
      Column() {
        Row() {
          Text(projectBrief.category)
            .fontSize(12)
            .fontColor('#2F6BFF')
          Text(projectBrief.preliminaryDeadline)
            .fontSize(12)
            .fontColor('#B45309')
            .margin({ left: 12 })
        }
        Text(projectBrief.topicTitle)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1D2433')
          .maxLines(2)
          .margin({ top: 8 })
        Text(projectBrief.pitch)
          .fontSize(12)
          .fontColor('#7A7F87')
          .maxLines(2)
          .margin({ top: 6 })
      }
      .padding(16)
      .margin({ left: 16, right: 16, top: 4, bottom: 8 })
      .borderRadius(12)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 6, color: '#12000000', offsetX: 0, offsetY: 2 })
      Row() {
        Column() {
          Text('今日概览')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1D2433')
          Text('1 个普通日程 · 1 个 AI 子任务 · 有临近截止任务')
            .fontSize(12)
            .fontColor('#7A7F87')
            .margin({ top: 4 })
        }
        .layoutWeight(1)
        Text('新增')
          .fontSize(14)
          .fontColor('#2F6BFF')
          .onClick(() => {
            this.openPage('pages/CreateEventPage')
          })
      }
      .padding({ left: 16, right: 16, top: 8, bottom: 12 })
      ScheduleCard({
        title: '完成 AI 拆解结果确认页',
        timeRange: '20:00 - 21:30',
        tag: 'AI 子任务',
        accent: '#2F6BFF'
      })
      ScheduleCard({
        title: '三人每日同步',
        timeRange: '22:00 - 22:10',
        tag: '普通日程',
        accent: '#16A34A'
      })
      Row() {
        Button('创建长期目标')
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#2F6BFF')
          .onClick(() => {
            this.openPage('pages/CreateLongEventPage')
          })
        Button('目标详情')
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#16A34A')
          .margin({ left: 10 })
          .onClick(() => {
            this.openPage('pages/LongEventDetailPage')
          })
      }
      .padding({ left: 16, right: 16, top: 2, bottom: 10 })
      Column() {
        Text('相关事件')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#1D2433')
          .margin({ bottom: 8 })
        ForEach(demoCalendarEvents, (item: CalendarEvent) => {
          Text(item.title)
            .fontSize(14)
            .fontColor('#1D2433')
            .margin({ bottom: 6 })
        }, (item: CalendarEvent) => item.id)
      }
      .padding(16)
      .margin({ left: 16, right: 16, top: 4 })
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
