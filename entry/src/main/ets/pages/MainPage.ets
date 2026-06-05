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
  icon: string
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
  @State selectedDate: string = '2026-06-03'
  @State selectedDateLabel: string = 'June 3'
  @State smartListTitle: string = 'June 3 Smart List'
  @State dayEvents: CalendarEvent[] = []
  @State dayEventsLoaded: boolean = false

  private navItems: NavItem[] = [
    { id: 'calendar', icon: 'Cal', label: '日历' },
    { id: 'ai', icon: 'AI', label: 'AI' },
    { id: 'dashboard', icon: 'Goal', label: '看板' },
    { id: 'profile', icon: 'Me', label: '我的' }
  ]

  private monthRows: MonthCell[][] = [
    [
      { id: 'm1', label: '28', muted: true, active: false, dots: [] },
      { id: 'm2', label: '29', muted: true, active: false, dots: [] },
      { id: 'm3', label: '30', muted: true, active: false, dots: [] },
      { id: 'm4', label: '31', muted: true, active: false, dots: [] },
      { id: 'm5', label: '1', muted: false, active: false, dots: ['#6CA6A3', '#A69BCB'] },
      { id: 'm6', label: '2', muted: false, active: false, dots: ['#A69BCB'] },
      { id: 'm7', label: '3', muted: false, active: true, dots: ['#6CA6A3'] }
    ],
    [
      { id: 'm8', label: '4', muted: false, active: false, dots: ['#6CA6A3'] },
      { id: 'm9', label: '5', muted: false, active: false, dots: ['#6CA6A3'] },
      { id: 'm10', label: '6', muted: false, active: false, dots: ['#6CA6A3', '#A69BCB', '#E8A08C'] },
      { id: 'm11', label: '7', muted: false, active: false, dots: ['#A69BCB'] },
      { id: 'm12', label: '8', muted: false, active: false, dots: ['#6CA6A3'] },
      { id: 'm13', label: '9', muted: false, active: false, dots: ['#E8A08C'] },
      { id: 'm14', label: '10', muted: false, active: false, dots: [] }
    ],
    [
      { id: 'm15', label: '11', muted: false, active: false, dots: ['#6CA6A3'] },
      { id: 'm16', label: '12', muted: false, active: false, dots: ['#6CA6A3', '#A69BCB'] },
      { id: 'm17', label: '13', muted: false, active: false, dots: ['#6CA6A3', '#E8A08C'] },
      { id: 'm18', label: '14', muted: false, active: false, dots: ['#A69BCB'] },
      { id: 'm19', label: '15', muted: false, active: false, dots: ['#6CA6A3', '#A69BCB'] },
      { id: 'm20', label: '16', muted: false, active: false, dots: [] },
      { id: 'm21', label: '17', muted: false, active: false, dots: [] }
    ],
    [
      { id: 'm22', label: '18', muted: false, active: false, dots: ['#6CA6A3'] },
      { id: 'm23', label: '19', muted: false, active: false, dots: ['#6CA6A3', '#A69BCB'] },
      { id: 'm24', label: '20', muted: false, active: false, dots: ['#6CA6A3', '#A69BCB', '#E8A08C'] },
      { id: 'm25', label: '21', muted: false, active: false, dots: ['#6CA6A3'] },
      { id: 'm26', label: '22', muted: false, active: false, dots: ['#6CA6A3', '#A69BCB'] },
      { id: 'm27', label: '23', muted: false, active: false, dots: ['#E8A08C'] },
      { id: 'm28', label: '24', muted: false, active: false, dots: ['#E8A08C'] }
    ]
  ]

  private goalCards: GoalCardItem[] = [
    { id: 'g1', title: 'A3 Submission', due: 'Jun 7', progress: 75, accent: '#6CA6A3' },
    { id: 'g2', title: 'Club Event Planning', due: 'Jun 12', progress: 50, accent: '#A69BCB' },
    { id: 'g3', title: 'Semester Thesis', due: 'Jun 20', progress: 65, accent: '#E8A08C' }
  ]

  private goalNodes: GoalNode[] = [
    { id: 'n1', title: 'Requirement Map', note: 'Completed', color: '#DCD6F2', completed: true },
    { id: 'n2', title: 'AI Planning', note: 'Ongoing', color: '#7BAAA7', completed: false },
    { id: 'n3', title: 'Data & API', note: 'Due in 3 days', color: '#F5D8C8', completed: false },
    { id: 'n4', title: 'PPT Drafting', note: 'Approaching DDL', color: '#E99582', completed: false },
    { id: 'n5', title: 'Final Editing', note: 'Ongoing', color: '#7BAAA7', completed: false }
  ]

  private openPage(url: string): void {
    router.pushUrl({ url: url })
  }

  aboutToAppear(): void {
    this.loadSelectedDayEvents(this.selectedDate)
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
    if (cell.muted) {
      return `2026-05-${cell.label.length === 1 ? `0${cell.label}` : cell.label}`
    }
    return `2026-06-${cell.label.length === 1 ? `0${cell.label}` : cell.label}`
  }

  private selectMonthCell(cell: MonthCell): void {
    const dateValue = this.monthCellDate(cell)
    const dateLabel = `${dateValue.substring(5, 7) === '05' ? 'May' : 'June'} ${Number(dateValue.substring(8, 10))}`
    this.selectedDate = dateValue
    this.selectedDateLabel = dateLabel
    this.smartListTitle = `${dateLabel} Smart List`
    this.dayEventsLoaded = false
    this.dayEvents = []
    this.loadSelectedDayEvents(dateValue)
  }

  @Builder
  private MonthCalendar() {
    Column() {
      Row() {
        Text('<')
          .fontSize(24)
          .fontColor('#111111')
        Text('June 2026')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .textAlign(TextAlign.Center)
          .layoutWeight(1)
        Text('>')
          .fontSize(24)
          .fontColor('#111111')
      }
      .margin({ bottom: 12 })
      Row() {
        ForEach(['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'], (label: string) => {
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
        Text('A3')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .borderRadius(16)
          .backgroundColor('#6CA6A3')
        Text('A3 Point')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .margin({ left: 10 })
      }
      .layoutWeight(1)
      if (showProfile) {
        Text('Me')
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
      Text('Good evening, Alex')
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
      Text('AI Daily Summary: Today, finish API alignment, review AI sub-tasks, and keep one free slot for final editing.')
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
        Text('Doc')
          .fontSize(11)
          .fontColor(item.accent)
          .padding({ left: 8, right: 8, top: 5, bottom: 5 })
          .borderRadius(7)
          .backgroundColor('#F3F7F6')
      }
      Text(`Due: ${item.due}`)
        .fontSize(14)
        .fontColor('#111111')
        .margin({ top: 10 })
      Row() {
        Text('Progress:')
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
      tag: item.type === 'subtask' ? 'AI Sub-task' : 'Schedule',
      accent: item.type === 'subtask' ? '#A69BCB' : '#6CA6A3'
    })
  }

  @Builder
  private EmptySelectedDay() {
    Column() {
      Text('No schedules for this date')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
      Text('Tap Add Schedule to create one for the selected day.')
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
        this.SectionTitle('Long-term Goals')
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

        Button('Add Schedule')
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
        Button('Manage Schedules')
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
        Text('AI Schedule Import & Assistant')
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .padding({ left: 28, right: 28, top: 18, bottom: 20 })

        Column() {
          Text('Scan or Upload')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Text('Schedule Source')
            .fontSize(28)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
          Row() {
            Button('Camera')
              .layoutWeight(1)
              .height(54)
              .backgroundColor('#FFFFFF')
              .fontColor('#111111')
              .border({ width: 1, color: '#B9D4D1' })
              .borderRadius(12)
              .onClick(() => {
                this.openPage('pages/ImportSchedulePage')
              })
            Button('Document')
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
          Text('AI Recognition Result')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
            .margin({ bottom: 16 })
          Column() {
            Text('CS101 Guest Lecture')
              .fontSize(17)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
            Text('Friday 2PM, Room 301')
              .fontSize(16)
              .fontColor('#111111')
              .margin({ top: 4 })
            Text('Club Meeting 路 Thursday 6PM')
              .fontSize(16)
              .fontColor('#111111')
              .margin({ top: 16 })
          }
          .width('100%')
          .padding(16)
          .borderRadius(12)
          .backgroundColor('#FFFFFF')
          Row() {
            Button('Confirm')
              .layoutWeight(1)
              .height(46)
              .backgroundColor('#6CA6A3')
              .borderRadius(12)
              .onClick(() => {
                this.openPage('pages/ImportSchedulePage')
              })
            Button('Adjust')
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

        Button('Start Long Goal AI Planning')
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
      Text(item.completed ? 'Completed' : 'Stage')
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
        Text('A3 Point Goal Board')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding({ top: 28, bottom: 18 })

        Column() {
          Text('Major goal')
            .fontSize(23)
            .fontColor('#111111')
          Text('A3 Preliminary Submission')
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

        Text('Goal Stages')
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
          title: 'Smart Slot: 45 mins free now',
          timeRange: '20:00 - 20:45',
          reason: 'AI suggests reviewing the API plan before final editing.'
        })
        .margin({ left: 28, right: 28, bottom: 14 })

        Column() {
          Text('Timeline')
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
            Text('Jun 1\nStarted')
              .fontSize(14)
              .fontColor('#111111')
              .layoutWeight(1)
            Text('Jun 4\nOngoing')
              .fontSize(14)
              .fontColor('#111111')
              .textAlign(TextAlign.Center)
              .layoutWeight(1)
            Text('Jun 7\nGoal')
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

        Button('Open Full Dashboard')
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
        Column()
          .height(140)
          .width('100%')
          .backgroundColor('#7BAAA7')
        Text(sessionStore.currentNickname())
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .margin({ top: -10 })
        Text('Computer Science')
          .fontSize(18)
          .fontColor('#111111')
          .margin({ top: 4 })

        this.SectionTitle('Personal Stats')
        Row() {
          this.StatCard('Tasks\nCompleted', '452', '#7BAAA7')
          this.StatCard('Study\nHours', '120h', '#DCD6F2')
          this.StatCard('Goal\nStreaks', '14 days', '#F5D8C8')
        }
        .padding({ left: 28, right: 28 })

        this.SectionTitle('Settings')
        this.SettingRow('Manage Schedules', 'pages/ManageSchedulePage')
        this.SettingRow('Privacy')
        this.SettingRow('Import Settings')
        this.SettingRow('Theme')
        this.SettingRow('Login / Register', 'pages/AuthPage')
        this.SettingRow('Permission Guide', 'pages/PermissionGuidePage')
        this.SettingRow('Manage Custom Projects', 'pages/ProjectManagePage')
        this.SettingRow('Create Long-term Goal', 'pages/CreateLongEventPage')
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
  private BottomNav() {
    Row() {
      ForEach(this.navItems, (item: NavItem) => {
        Column() {
          Text(item.icon)
            .fontSize(13)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.activeTab === item.id ? '#5E908D' : '#7F8583')
            .width(54)
            .height(30)
            .textAlign(TextAlign.Center)
            .borderRadius(10)
            .backgroundColor(this.activeTab === item.id ? '#DDECEA' : '#00000000')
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

