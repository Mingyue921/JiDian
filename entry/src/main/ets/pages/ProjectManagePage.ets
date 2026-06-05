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
  @State statusText: string = 'Loading projects'

  aboutToAppear(): void {
    this.loadProjects()
  }

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  private loadProjects(): void {
    this.statusText = 'Loading projects'
    backendApi.getLongTermEvents(sessionStore.currentUserId()).then((response) => {
      const envelope = JSON.parse(response.body) as ApiEnvelope<LongTermProject[]>
      this.projects = envelope.data
      this.statusText = this.projects.length > 0 ? `${this.projects.length} custom goal(s)` : 'No custom goals yet'
    }).catch((error: Error) => {
      this.statusText = `Load failed: ${error.message}`
    })
  }

  private openProject(id: number): void {
    router.pushUrl({
      url: 'pages/LongEventDetailPage',
      params: { longEventId: id }
    })
  }

  private deleteProject(id: number): void {
    this.statusText = 'Deleting goal...'
    backendApi.deleteLongTermEvent(id).then(() => {
      this.statusText = 'Goal deleted'
      this.loadProjects()
    }).catch((error: Error) => {
      this.statusText = `Delete failed: ${error.message}`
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
      Text('Custom Goals')
        .fontSize(25)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
        .layoutWeight(1)
      Text('Refresh')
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
          Text(`Due: ${item.final_ddl}`)
            .fontSize(14)
            .fontColor('#111111')
            .margin({ top: 8 })
          Text(`${item.completed_count !== undefined ? item.completed_count : Number(item.completedSubtasks || 0)}/${item.subtask_count !== undefined ? item.subtask_count : (item.totalSubtasks || 0)} sub-tasks completed`)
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
        Button('Open')
          .layoutWeight(1)
          .height(42)
          .backgroundColor('#6CA6A3')
          .borderRadius(12)
          .onClick(() => {
            this.openProject(item.id)
          })
        Button('Delete')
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
        Button('Create Goal')
          .layoutWeight(1)
          .height(44)
          .backgroundColor('#6CA6A3')
          .borderRadius(12)
          .onClick(() => {
            router.pushUrl({ url: 'pages/CreateLongEventPage' })
          })
        Button('Import')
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
        .fontColor(this.statusText.indexOf('failed') >= 0 ? '#B45309' : '#5E908D')
        .padding({ left: 28, right: 28, bottom: 10 })

      Scroll() {
        Column() {
          ForEach(this.projects, (item: LongTermProject) => {
            this.ProjectCard(item)
          }, (item: LongTermProject) => String(item.id))

          if (this.projects.length === 0) {
            Column() {
              Text('No custom goals yet')
                .fontSize(22)
                .fontWeight(FontWeight.Bold)
                .fontColor('#111111')
              Text('Create a long-term goal and AI will split it into manageable sub-tasks.')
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
