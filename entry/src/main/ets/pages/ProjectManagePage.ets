import { router } from '@kit.ArkUI'
import { backendApi } from '../data/api/BackendApi'
import { sessionStore } from '../data/session/SessionStore'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

interface LongTermProject {
  id: number
  user_id: number
  title: string
  description: string
  final_ddl: string
  progress?: number
  subtask_count?: number
  completed_count?: number
  totalSubtasks?: number
  completedSubtasks?: string
  status: string
}

@Entry
@Component
struct ProjectManagePage {
  @State projects: LongTermProject[] = []
  @State statusText: string = '正在加载目标'

  aboutToAppear(): void {
    this.loadProjects()
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private loadProjects(): void {
    this.statusText = '正在加载目标'
    backendApi.getLongTermEvents(sessionStore.currentUserId()).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<LongTermProject[]>
      this.projects = envelope.data
      this.statusText = this.projects.length > 0 ? `${this.projects.length} 个长期目标` : '还没有长期目标'
    }).catch((error: Error) => {
      this.statusText = `加载失败： ${error.message}`
    })
  }

  private openProject(id: number): void {
    router.pushUrl({
      url: 'pages/LongEventDetailPage',
      params: { longEventId: id }
    })
  }

  private deleteProject(id: number): void {
    this.statusText = '删eting goal...'
    backendApi.deleteLongTermEvent(id).then(() => {
      this.statusText = '目标已删除'
      this.loadProjects()
    }).catch((error: Error) => {
      this.statusText = `删除失败： ${error.message}`
    })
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
      Text('长期目标')
        .fontSize(25)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .layoutWeight(1)
      Text('刷新')
        .fontSize(14)
        .fontColor('#5E908D')
        .onClick(() => {
          this.loadProjects()
        })
    }
    .padding({ left: 24, right: 24, top: 30, bottom: 12 })
  }

  @Builder
  private ProjectCard(item: LongTermProject) {
    Column() {
      Row() {
        Column() {
          Text(item.title)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#111111')
            .maxLines(2)
          Text(`截止： ${item.final_ddl}`)
            .fontSize(14)
            .fontColor('#111111')
            .margin({ top: 8 })
          Text(`${item.completed_count !== undefined ? item.completed_count : Number(item.completedSubtasks || 0)}/${item.subtask_count !== undefined ? item.subtask_count : (item.totalSubtasks || 0)} 个子任务已完成`)
            .fontSize(13)
            .fontColor('#686F6D')
            .margin({ top: 6 })
        }
        .layoutWeight(1)
        Text(`${item.progress || 0}%`)
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
      }
      Progress({ value: item.progress || 0 })
        .width('100%')
        .height(8)
        .color('#6CA6A3')
        .backgroundColor('#E6E5E3')
        .margin({ top: 14 })
      Row() {
        Button('打开')
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#6CA6A3')
          .borderRadius(12)
          .onClick(() => {
            this.openProject(item.id)
          })
        Button('删除')
          .layoutWeight(1)
          .height(42)
          .margin({ left: 12 })
          .backgroundColor('#E99582')
          .borderRadius(12)
          .onClick(() => {
            this.deleteProject(item.id)
          })
      }
      .margin({ top: 16 })
    }
    .padding(18)
    .margin({ left: 28, right: 28, bottom: 14 })
    .border({ width: 1, color: '#DCE8E5' })
    .borderRadius(12)
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 8, color: '#12000000', offsetX: 0, offsetY: 4 })
  }

  build() {
    Column() {
      this.Header()
      Row() {
        Button('创建目标')
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#6CA6A3')
          .borderRadius(12)
          .onClick(() => {
            router.pushUrl({ url: 'pages/CreateLongEventPage' })
          })
        Button('导入')
          .layoutWeight(1)
          .height(44)
          .margin({ left: 12 })
          .backgroundColor('#A69BCB')
          .borderRadius(12)
          .onClick(() => {
            router.pushUrl({ url: 'pages/ImportSchedulePage' })
          })
      }
      .padding({ left: 28, right: 28, bottom: 12 })

      Text(this.statusText)
        .fontSize(13)
        .fontColor(this.statusText.indexOf('失败') >= 0 ? '#B45309' : '#5E908D')
        .padding({ left: 28, right: 28, bottom: 10 })

      Scroll() {
        Column() {
          ForEach(this.projects, (item: LongTermProject) => {
            this.ProjectCard(item)
          }, (item: LongTermProject) => String(item.id))

          if (this.projects.length === 0) {
            Column() {
              Text('还没有长期目标')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#111111')
              Text('创建长期目标后，系统会把它拆成可执行的子任务。')
                .fontSize(14)
                .fontColor('#686F6D')
                .lineHeight(20)
                .margin({ top: 8 })
            }
            .padding(22)
            .margin({ left: 28, right: 28, top: 20 })
            .borderRadius(18)
            .backgroundColor('#FFFFFF')
          }
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}

