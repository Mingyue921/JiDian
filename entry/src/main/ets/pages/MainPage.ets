import { router } from '@kit.ArkUI'
import { ProgressCard } from '../components/ProgressCard'
import { ScheduleCard } from '../components/ScheduleCard'
import { TimelineView } from '../components/TimelineView'
import { TodayRecommendationCard } from '../components/TodayRecommendationCard'
import { backendApi } from '../data/api/BackendApi'
import { CalendarEvent } from '../data/model/Models'
import { demoCalendarEvents, demoLongEvents, demoSubtasks } from '../data/mock/MockData'
import { sessionStore } from '../data/session/SessionStore'

interface NavItem {
  id: string
  label: string
}

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface BackendEvent {
  id: number
  user_id: number
  title: string
  start_time: string
  end_time: string
  type?: string
  source?: string
}

interface GoalCardItem {
  id: string
  title: string
  due: string
  progress: number
  accent: string
}

interface MonthCell {
  id: string
  label: string
  dateValue: string
  muted: boolean
  active: boolean
  dots: string[]
}

interface GoalNode {
  id: string
  title: string
  note: string
  color: string
  completed: boolean
}

@Entry
@Component
struct MainPage {
  @State activeTab: string = 'calendar'
  @State selectedDate: string = ''
  @State selectedDateLabel: string = ''
  @State smartListTitle: string = ''
  @State monthTitle: string = ''
  @State visibleYear: number = 2026
  @State visibleMonth: number = 6
  @State monthRows: MonthCell[][] = []
  @State dayEvents: CalendarEvent[] = []
  @State dayEventsLoaded: boolean = false

  private navItems: NavItem[] = [
    { id: 'calendar', label: '日历' },
    { id: 'ai', label: '智能' },
    { id: 'dashboard', label: '看板' },
    { id: 'profile', label: '我的' }
  ]

  private goalCards: GoalCardItem[] = [
    { id: 'g1', title: '作品材料提交', due: '6月7日', progress: 75, accent: '#6CA6A3' },
    { id: 'g2', title: '社团活动筹备', due: '6月12日', progress: 50, accent: '#A69BCB' },
    { id: 'g3', title: '学期论文', due: '6月20日', progress: 65, accent: '#E8A08C' }
  ]

  private goalNodes: GoalNode[] = [
    { id: 'n1', title: '需求梳理', note: '已完成', color: '#DCD6F2', completed: true },
    { id: 'n2', title: '智能拆解', note: '进行中', color: '#7BAAA7', completed: false },
    { id: 'n3', title: '数据与接口', note: '剩余3天', color: '#F5D8C8', completed: false },
    { id: 'n4', title: '演示文稿', note: '临近截止', color: '#E99582', completed: false },
    { id: 'n5', title: '最终整理', note: '进行中', color: '#7BAAA7', completed: false }
  ]

  private openPage(url: string): void {
    router.pushUrl({ url: url })
  }

  aboutToAppear(): void {
    this.goToday()
  }

  private pad2(value: number): string {
    return value < 10 ? `0${value}` : `${value}`
  }

  private formatDate(date: Date): string {
    return `${date.getFullYear()}-${this.pad2(date.getMonth() + 1)}-${this.pad2(date.getDate())}`
  }

  private dateLabel(dateValue: string): string {
    return `${Number(dateValue.substring(5, 7))}月${Number(dateValue.substring(8, 10))}日`
  }

  private daysInMonth(year: number, month: number): number {
    return new Date(year, month, 0).getDate()
  }

  private dotsForDate(dateValue: string, muted: boolean): string[] {
    if (muted) {
      return []
    }
    const day = Number(dateValue.substring(8, 10))
    if (day % 10 === 0) {
      return []
    }
    if (day % 6 === 0) {
      return ['#6CA6A3', '#A69BCB', '#E8A08C']
    }
    if (day % 4 === 0) {
      return ['#6CA6A3', '#A69BCB']
    }
    if (day % 2 === 0) {
      return ['#6CA6A3']
    }
    return []
  }

  private buildMonthRows(year: number, month: number): MonthCell[][] {
    const rows: MonthCell[][] = []
    const firstWeekday = new Date(year, month - 1, 1).getDay()
    const currentDays = this.daysInMonth(year, month)
    const previousMonthDate = new Date(year, month - 2, 1)
    const previousYear = previousMonthDate.getFullYear()
    const previousMonth = previousMonthDate.getMonth() + 1
    const previousDays = this.daysInMonth(previousYear, previousMonth)
    const nextMonthDate = new Date(year, month, 1)
    const nextYear = nextMonthDate.getFullYear()
    const nextMonth = nextMonthDate.getMonth() + 1

    for (let rowIndex = 0; rowIndex < 6; rowIndex++) {
      const row: MonthCell[] = []
      for (let columnIndex = 0; columnIndex < 7; columnIndex++) {
        const index = rowIndex * 7 + columnIndex
        let cellYear = year
        let cellMonth = month
        let day = index - firstWeekday + 1
        let muted = false
        if (day < 1) {
          cellYear = previousYear
          cellMonth = previousMonth
          day = previousDays + day
          muted = true
        } else if (day > currentDays) {
          cellYear = nextYear
          cellMonth = nextMonth
          day = day - currentDays
          muted = true
        }
        const dateValue = `${cellYear}-${this.pad2(cellMonth)}-${this.pad2(day)}`
        row.push({
          id: `${rowIndex}-${columnIndex}-${dateValue}`,
          label: `${day}`,
          dateValue: dateValue,
          muted: muted,
          active: dateValue === this.selectedDate,
          dots: this.dotsForDate(dateValue, muted)
        })
      }
      rows.push(row)
    }
    return rows
  }

  private refreshMonth(year: number, month: number): void {
    this.visibleYear = year
    this.visibleMonth = month
    this.monthTitle = `${year}年${month}月`
    this.monthRows = this.buildMonthRows(year, month)
  }

  private setSelectedDate(dateValue: string): void {
    this.selectedDate = dateValue
    this.selectedDateLabel = this.dateLabel(dateValue)
    this.smartListTitle = `${this.selectedDateLabel}智能清单`
    this.dayEventsLoaded = false
    this.dayEvents = []
    this.loadSelectedDayEvents(dateValue)
  }

  private goToday(): void {
    const now = new Date()
    const dateValue = this.formatDate(now)
    this.refreshMonth(now.getFullYear(), now.getMonth() + 1)
    this.setSelectedDate(dateValue)
  }

  private shiftSelectedDay(offset: number): void {
    if (this.selectedDate.length === 0) {
      this.goToday()
      return
    }
    const base = new Date(`${this.selectedDate}T00:00:00`)
    base.setDate(base.getDate() + offset)
    const dateValue = this.formatDate(base)
    this.refreshMonth(base.getFullYear(), base.getMonth() + 1)
    this.setSelectedDate(dateValue)
  }

  private shiftVisibleMonth(offset: number): void {
    const monthDate = new Date(this.visibleYear, this.visibleMonth - 1 + offset, 1)
    this.refreshMonth(monthDate.getFullYear(), monthDate.getMonth() + 1)
  }

  private timeRangeOf(item: CalendarEvent): string {
    return `${item.startTime.substring(11, 16)} - ${item.endTime.substring(11, 16)}`
  }

  private selectedEvents(): CalendarEvent[] {
    if (this.dayEventsLoaded) {
      return this.dayEvents
    }
    return demoCalendarEvents.filter((item: CalendarEvent) => item.startTime.substring(0, 10) === this.selectedDate)
  }

  private loadSelectedDayEvents(date: string): void {
    backendApi.getEvents(sessionStore.currentUserId(), date).then((response) => {
      if (date !== this.selectedDate) {
        return
      }
      const envelope = JSON.parse(response.body) as ApiEnvelope<BackendEvent[]>
      this.dayEvents = envelope.data.map((item: BackendEvent): CalendarEvent => {
        return {
          id: String(item.id),
          userId: String(item.user_id),
          title: item.title,
          type: item.type === 'subtask' ? 'subtask' : 'normal',
          startTime: item.start_time,
          endTime: item.end_time
        }
      })
      this.dayEventsLoaded = true
    }).catch(() => {
      this.dayEventsLoaded = false
    })
  }

  private monthCellDate(cell: MonthCell): string {
    return cell.dateValue
  }

  private selectMonthCell(cell: MonthCell): void {
    const dateValue = this.monthCellDate(cell)
    if (cell.muted) {
      this.refreshMonth(Number(dateValue.substring(0, 4)), Number(dateValue.substring(5, 7)))
    }
    this.setSelectedDate(dateValue)
  }

  @Builder
  private MonthCalendar() {
    Column() {
      Row() {
        Text('<')
          .fontSize(24)
          .fontColor('#111111')
          .width(34)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.shiftVisibleMonth(-1)
          })
        Text(this.monthTitle)
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .textAlign(TextAlign.Center)
          .layoutWeight(1)
        Text('>')
          .fontSize(24)
          .fontColor('#111111')
          .width(34)
          .textAlign(TextAlign.Center)
          .onClick(() => {
            this.shiftVisibleMonth(1)
          })
      }
      .margin({ bottom: 12 })
      Row() {
        ForEach(['日', '一', '二', '三', '四', '五', '六'], (label: string) => {
          Text(label)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
            .textAlign(TextAlign.Center)
            .layoutWeight(1)
        }, (label: string) => label)
      }
      .margin({ bottom: 8 })
      ForEach(this.monthRows, (row: MonthCell[]) => {
        Row() {
          ForEach(row, (cell: MonthCell) => {
            Column() {
              Text(cell.label)
                .fontSize(17)
                .fontWeight(FontWeight.Medium)
                .fontColor(cell.muted ? '#8A8F8E' : '#111111')
              Row() {
                ForEach(cell.dots, (dot: string) => {
                  Column()
                    .width(6)
                    .height(6)
                    .borderRadius(3)
                    .backgroundColor(dot)
                    .margin({ left: 2, right: 2 })
                }, (dot: string) => `${cell.id}-${dot}`)
              }
              .height(10)
              .margin({ top: 4 })
            }
            .layoutWeight(1)
            .height(54)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .borderRadius(10)
            .backgroundColor(this.selectedDate === this.monthCellDate(cell) ? '#DDECEA' : '#00000000')
            .onClick(() => {
              this.selectMonthCell(cell)
            })
          }, (cell: MonthCell) => cell.id)
        }
      }, (row: MonthCell[]) => row[0].id)

      Row() {
        Button('前一天')
          .layoutWeight(1)
          .height(34)
          .fontSize(13)
          .fontColor('#111111')
          .backgroundColor('#F3F7F6')
          .borderRadius(10)
          .onClick(() => {
            this.shiftSelectedDay(-1)
          })
        Button('今天')
          .layoutWeight(1)
          .height(34)
          .margin({ left: 8, right: 8 })
          .fontSize(13)
          .fontColor('#FFFFFF')
          .backgroundColor('#6CA6A3')
          .borderRadius(10)
          .onClick(() => {
            this.goToday()
          })
        Button('后一天')
          .layoutWeight(1)
          .height(34)
          .fontSize(13)
          .fontColor('#111111')
          .backgroundColor('#F3F7F6')
          .borderRadius(10)
          .onClick(() => {
            this.shiftSelectedDay(1)
          })
      }
      .margin({ top: 12 })
    }
    .padding(18)
    .margin({ left: 28, right: 28, top: 4, bottom: 8 })
    .borderRadius(18)
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 10, color: '#12000000', offsetX: 0, offsetY: 5 })
  }

  @Builder
  private AppHeader(showProfile: boolean = true) {
    Row() {
      Row() {
        Text('迹')
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .borderRadius(16)
          .backgroundColor('#6CA6A3')
        Text('迹点')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .margin({ left: 10 })
      }
      .layoutWeight(1)
      if (showProfile) {
        Text('我')
          .fontSize(13)
          .fontWeight(FontWeight.Medium)
          .fontColor('#111111')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .border({ width: 2, color: '#111111' })
          .borderRadius(18)
      }
    }
    .padding({ left: 28, right: 28, top: 26, bottom: 12 })
  }

  @Builder
  private SectionTitle(title: string) {
    Text(title)
      .fontSize(25)
      .fontWeight(FontWeight.Bold)
      .fontColor('#111111')
      .padding({ left: 28, right: 28, top: 18, bottom: 12 })
  }

  @Builder
  private HeroSummary() {
    Column() {
      Text('晚上好')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
      Text('今日建议：完成接口联调，复核智能拆解任务，并预留一段空闲时间做最终整理。')
        .fontSize(15)
        .fontColor('#F7FFFF')
        .lineHeight(22)
        .margin({ top: 10 })
    }
    .padding(22)
    .margin({ left: 28, right: 28, top: 8, bottom: 14 })
    .borderRadius(18)
    .backgroundColor('#6CA6A3')
    .shadow({ radius: 14, color: '#26000000', offsetX: 0, offsetY: 8 })
  }

  @Builder
  private GoalCard(item: GoalCardItem) {
    Column() {
      Row() {
        Text(item.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .maxLines(2)
          .layoutWeight(1)
        Text('目标')
          .fontSize(11)
          .fontColor(item.accent)
          .padding({ left: 8, right: 8, top: 5, bottom: 5 })
          .borderRadius(7)
          .backgroundColor('#F3F7F6')
      }
      Text(`截止：${item.due}`)
        .fontSize(14)
        .fontColor('#111111')
        .margin({ top: 10 })
      Row() {
        Text('进度：')
          .fontSize(14)
          .fontColor('#111111')
          .layoutWeight(1)
        Text(`${item.progress}%`)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
      }
      .margin({ top: 8 })
      Progress({ value: item.progress })
        .width('100%')
        .height(8)
        .color(item.accent)
        .backgroundColor('#E6E5E3')
        .margin({ top: 6 })
    }
    .width(228)
    .height(142)
    .padding(16)
    .margin({ right: 12 })
    .border({ width: 1, color: '#D9E5E2' })
    .borderRadius(10)
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 8, color: '#16000000', offsetX: 0, offsetY: 3 })
  }

  @Builder
  private SmartTask(item: CalendarEvent) {
    ScheduleCard({
      title: item.title,
      timeRange: this.timeRangeOf(item),
      tag: item.type === 'subtask' ? '智能子任务' : '日程',
      accent: item.type === 'subtask' ? '#A69BCB' : '#6CA6A3'
    })
  }

  @Builder
  private EmptySelectedDay() {
    Column() {
      Text('这一天还没有日程')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
      Text('点击“新增日程”，为选中的日期安排事项。')
        .fontSize(13)
        .fontColor('#686F6D')
        .margin({ top: 6 })
    }
    .width('86%')
    .padding(18)
    .borderRadius(14)
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 8, color: '#10000000', offsetX: 0, offsetY: 4 })
  }

  @Builder
  private HomeCalendarTab() {
    Scroll() {
      Column() {
        this.AppHeader()
        this.HeroSummary()
        this.MonthCalendar()
        this.SectionTitle('长期目标')
        Scroll() {
          Row() {
            ForEach(this.goalCards, (item: GoalCardItem) => {
              this.GoalCard(item)
            }, (item: GoalCardItem) => item.id)
          }
          .padding({ left: 28, right: 16, bottom: 4 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)

        Text(this.smartListTitle)
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .padding({ left: 28, right: 28, top: 18, bottom: 12 })
        if (this.selectedEvents().length > 0) {
          ForEach(this.selectedEvents(), (item: CalendarEvent) => {
            this.SmartTask(item)
          }, (item: CalendarEvent) => item.id)
        } else {
          this.EmptySelectedDay()
        }

        Button('新增日程')
          .width('86%')
          .height(46)
          .margin({ top: 6, bottom: 20 })
          .backgroundColor('#6CA6A3')
          .borderRadius(14)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/CreateEventPage',
              params: {
                date: this.selectedDate
              }
            })
          })
        Button('管理日程')
          .width('86%')
          .height(44)
          .margin({ bottom: 20 })
          .backgroundColor('#A69BCB')
          .borderRadius(14)
          .onClick(() => {
            router.pushUrl({
              url: 'pages/ManageSchedulePage',
              params: {
                date: this.selectedDate
              }
            })
          })
      }
    }
    .layoutWeight(1)
  }

  @Builder
  private AiTab() {
    Scroll() {
      Column() {
        this.AppHeader()
        Text('智能日程导入')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .padding({ left: 28, right: 28, top: 18, bottom: 20 })

        Column() {
          Text('拍照或上传')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Text('日程来源')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Row() {
            Button('拍照')
              .layoutWeight(1)
              .height(54)
              .backgroundColor('#FFFFFF')
              .fontColor('#111111')
              .border({ width: 1, color: '#B9D4D1' })
              .borderRadius(12)
              .onClick(() => {
                this.openPage('pages/ImportSchedulePage')
              })
            Button('文档')
              .layoutWeight(1)
              .height(54)
              .margin({ left: 12 })
              .backgroundColor('#FFFFFF')
              .fontColor('#111111')
              .border({ width: 1, color: '#B9D4D1' })
              .borderRadius(12)
              .onClick(() => {
                this.openPage('pages/ImportSchedulePage')
              })
          }
          .margin({ top: 26 })
        }
        .height(250)
        .justifyContent(FlexAlign.Center)
        .padding(22)
        .margin({ left: 28, right: 28, bottom: 22 })
        .border({ width: 2, color: '#6CA6A3' })
        .borderRadius(18)
        .backgroundColor('#EAF6F2')

        Column() {
          Text('智能识别结果')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
            .margin({ bottom: 16 })
          Column() {
            Text('课程讲座')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            Text('周五 14:00，301教室')
              .fontSize(16)
              .fontColor('#111111')
              .margin({ top: 4 })
            Text('社团会议 · 周四 18:00')
              .fontSize(16)
              .fontColor('#111111')
              .margin({ top: 16 })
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
                this.openPage('pages/ImportSchedulePage')
              })
            Button('调整')
              .layoutWeight(1)
              .height(46)
              .margin({ left: 14 })
              .backgroundColor('#E99582')
              .borderRadius(12)
              .onClick(() => {
                this.openPage('pages/ImportSchedulePage')
              })
          }
          .margin({ top: 18 })
        }
        .padding(20)
        .margin({ left: 28, right: 28, bottom: 20 })
        .borderRadius(18)
        .backgroundColor('#E8E1F4')

        Button('开始长期目标智能拆解')
          .width('86%')
          .height(46)
          .margin({ bottom: 24 })
          .backgroundColor('#7BAAA7')
          .borderRadius(14)
          .onClick(() => {
            this.openPage('pages/AiDecomposeResultPage')
          })
      }
    }
    .layoutWeight(1)
  }

  @Builder
  private GoalNodeCard(item: GoalNode, widthValue: number) {
    Column() {
      Text(item.completed ? '已完成' : '阶段')
        .fontSize(12)
        .fontWeight(FontWeight.Bold)
        .fontColor(item.color === '#7BAAA7' || item.color === '#E99582' ? '#F8FFFF' : '#5C6462')
        .margin({ bottom: 10 })
      Text(item.title)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(item.color === '#7BAAA7' || item.color === '#E99582' ? '#FFFFFF' : '#111111')
        .textAlign(TextAlign.Center)
        .maxLines(2)
      Text(item.note)
        .fontSize(14)
        .fontColor(item.color === '#7BAAA7' || item.color === '#E99582' ? '#FFFFFF' : '#111111')
        .maxLines(2)
        .margin({ top: 8 })
    }
    .width(widthValue)
    .height(138)
    .justifyContent(FlexAlign.Center)
    .padding(16)
    .margin({ right: 12 })
    .borderRadius(18)
    .backgroundColor(item.color)
    .shadow({ radius: 8, color: '#18000000', offsetX: 0, offsetY: 4 })
  }

  @Builder
  private DashboardTab() {
    Scroll() {
      Column() {
        Text('迹点目标看板')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ top: 28, bottom: 18 })

        Column() {
          Text('主要目标')
            .fontSize(23)
            .fontColor('#111111')
          Text('作品材料提交')
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
            .margin({ top: 8 })
        }
        .width('90%')
        .padding(22)
        .borderRadius(18)
        .backgroundColor('#FFFFFF')
        .shadow({ radius: 14, color: '#1A000000', offsetX: 0, offsetY: 8 })

        Text('目标阶段')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .padding({ left: 28, right: 28, top: 28, bottom: 12 })
        Scroll() {
          Row() {
            ForEach(this.goalNodes, (item: GoalNode) => {
              this.GoalNodeCard(item, 220)
            }, (item: GoalNode) => item.id)
          }
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .padding({ left: 28, right: 16, bottom: 22 })

        TodayRecommendationCard({
          title: '智能推荐：当前空闲45分钟',
          timeRange: '20:00 - 20:45',
          reason: '建议先复核接口方案，再进入最终整理。'
        })
        .margin({ left: 28, right: 28, bottom: 14 })

        Column() {
          Text('时间线')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Progress({ value: demoLongEvents[0].progress })
            .width('100%')
            .height(10)
            .color('#6CA6A3')
            .backgroundColor('#E7E5E1')
            .margin({ top: 22 })
          Row() {
            Text('6月1日\n开始')
              .fontSize(14)
              .fontColor('#111111')
              .layoutWeight(1)
            Text('6月4日\n进行中')
              .fontSize(14)
              .fontColor('#111111')
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
            Text('6月7日\n截止')
              .fontSize(14)
              .fontColor('#111111')
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
          }
          .margin({ top: 14 })
        }
        .padding(20)
        .margin({ left: 28, right: 28, bottom: 18 })
        .borderRadius(18)
        .backgroundColor('#FFFFFF')
        .shadow({ radius: 10, color: '#16000000', offsetX: 0, offsetY: 5 })

        Button('打开完整看板')
          .width('86%')
          .height(46)
          .margin({ bottom: 24 })
          .backgroundColor('#6CA6A3')
          .borderRadius(14)
          .onClick(() => {
            this.openPage('pages/DashboardPage')
          })
      }
    }
    .layoutWeight(1)
  }

  @Builder
  private ProfileTab() {
    Scroll() {
      Column() {
        Text(sessionStore.currentNickname())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .margin({ top: 32 })
        Text('专注日程与目标管理')
          .fontSize(18)
          .fontColor('#111111')
          .margin({ top: 4 })

        this.SectionTitle('个人统计')
        Row() {
          this.StatCard('完成\n任务', '452', '#7BAAA7')
          this.StatCard('专注\n时长', '120h', '#DCD6F2')
          this.StatCard('连续\n达成', '14天', '#F5D8C8')
        }
        .padding({ left: 28, right: 28 })

        this.SectionTitle('设置')
        this.SettingRow('管理日程', 'pages/ManageSchedulePage')
        this.SettingRow('隐私')
        this.SettingRow('导入设置')
        this.SettingRow('主题')
        this.SettingRow('登录 / 注册', 'pages/AuthPage')
        this.SettingRow('权限说明', 'pages/PermissionGuidePage')
        this.SettingRow('管理长期目标', 'pages/ProjectManagePage')
        this.SettingRow('创建长期目标', 'pages/CreateLongEventPage')
      }
    }
    .layoutWeight(1)
  }

  @Builder
  private StatCard(label: string, value: string, color: string) {
    Column() {
      Text(label)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .maxLines(2)
      Blank()
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
    }
    .layoutWeight(1)
    .height(132)
    .padding(16)
    .margin({ right: 10 })
    .borderRadius(10)
    .backgroundColor(color)
    .shadow({ radius: 8, color: '#14000000', offsetX: 0, offsetY: 4 })
  }

  @Builder
  private SettingRow(title: string, url: string = '') {
    Row() {
      Text(title)
        .fontSize(18)
        .fontColor('#111111')
        .layoutWeight(1)
      Text('>')
        .fontSize(22)
        .fontColor('#8A8F8E')
    }
    .height(54)
    .padding({ left: 18, right: 18 })
    .margin({ left: 28, right: 28, bottom: 10 })
    .border({ width: 1, color: '#D9E5E2' })
    .borderRadius(10)
    .backgroundColor('#FFFFFF')
    .onClick(() => {
      if (url.length > 0) {
        this.openPage(url)
      }
    })
  }

  @Builder
  private NavIcon(id: string, active: boolean) {
    Stack() {
      if (id === 'calendar') {
        Column() {
          Row() {
            Column()
              .width(5)
              .height(5)
              .borderRadius(3)
              .backgroundColor(active ? '#5E908D' : '#7F8583')
            Column()
              .width(5)
              .height(5)
              .borderRadius(3)
              .backgroundColor(active ? '#5E908D' : '#7F8583')
              .margin({ left: 5 })
          }
          .margin({ bottom: 5 })
          Row() {
            Column()
              .width(5)
              .height(5)
              .borderRadius(3)
              .backgroundColor(active ? '#5E908D' : '#7F8583')
            Column()
              .width(5)
              .height(5)
              .borderRadius(3)
              .backgroundColor(active ? '#5E908D' : '#7F8583')
              .margin({ left: 5 })
          }
        }
        .width(22)
        .height(22)
        .padding(4)
        .border({ width: 2, color: active ? '#5E908D' : '#7F8583' })
        .borderRadius(7)
      } else if (id === 'ai') {
        Stack() {
          Column()
            .width(18)
            .height(3)
            .borderRadius(2)
            .backgroundColor(active ? '#5E908D' : '#7F8583')
            .rotate({ angle: 34 })
          Column()
            .width(18)
            .height(3)
            .borderRadius(2)
            .backgroundColor(active ? '#5E908D' : '#7F8583')
            .rotate({ angle: -34 })
          Circle()
            .width(8)
            .height(8)
            .fill(active ? '#5E908D' : '#7F8583')
            .position({ x: 8, y: 0 })
          Circle()
            .width(8)
            .height(8)
            .fill(active ? '#5E908D' : '#7F8583')
            .position({ x: 0, y: 15 })
          Circle()
            .width(8)
            .height(8)
            .fill(active ? '#5E908D' : '#7F8583')
            .position({ x: 16, y: 15 })
        }
        .width(24)
        .height(24)
      } else if (id === 'dashboard') {
        Row() {
          Column()
            .width(5)
            .height(12)
            .borderRadius(3)
            .backgroundColor(active ? '#5E908D' : '#7F8583')
          Column()
            .width(5)
            .height(20)
            .borderRadius(3)
            .backgroundColor(active ? '#5E908D' : '#7F8583')
            .margin({ left: 5 })
          Column()
            .width(5)
            .height(16)
            .borderRadius(3)
            .backgroundColor(active ? '#5E908D' : '#7F8583')
            .margin({ left: 5 })
        }
        .height(24)
        .alignItems(VerticalAlign.Bottom)
      } else {
        Column() {
          Circle()
            .width(9)
            .height(9)
            .fill(active ? '#5E908D' : '#7F8583')
          Column()
            .width(22)
            .height(11)
            .borderRadius(8)
            .backgroundColor(active ? '#5E908D' : '#7F8583')
            .margin({ top: 3 })
        }
        .width(24)
        .height(24)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width(54)
    .height(30)
  }

  @Builder
  private BottomNav() {
    Row() {
      ForEach(this.navItems, (item: NavItem) => {
        Column() {
          this.NavIcon(item.id, this.activeTab === item.id)
          Text(item.label)
            .fontSize(12)
            .fontColor(this.activeTab === item.id ? '#5E908D' : '#7F8583')
            .margin({ top: 2 })
        }
        .layoutWeight(1)
        .height(68)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .onClick(() => {
          this.activeTab = item.id
        })
      }, (item: NavItem) => item.id)
    }
    .padding({ left: 18, right: 18, bottom: 6 })
    .backgroundColor('#FBFBF8')
    .shadow({ radius: 10, color: '#12000000', offsetX: 0, offsetY: -4 })
  }

  build() {
    Column() {
      if (this.activeTab === 'calendar') {
        this.HomeCalendarTab()
      } else if (this.activeTab === 'ai') {
        this.AiTab()
      } else if (this.activeTab === 'dashboard') {
        this.DashboardTab()
      } else {
        this.ProfileTab()
      }
      this.BottomNav()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}

