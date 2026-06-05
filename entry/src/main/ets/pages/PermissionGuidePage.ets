import { router } from '@kit.ArkUI'

interface PermissionItem {
  id: string
  title: string
  detail: string
  status: string
  accent: string
}

@Entry
@Component
struct PermissionGuidePage {
  @State statusText: string = '使用截图导入、提醒和系统日历同步前，请先确认设备权限。'

  private items: PermissionItem[] = [
    {
      id: 'photo',
      title: '相册与截图',
      detail: '用于选择截图并进行智能识别。',
      status: '需要接入图片选择能力',
      accent: '#6CA6A3'
    },
    {
      id: 'calendar',
      title: '系统日历',
      detail: '用于在手机日历中创建、更新和删除日程。',
      status: '需要日历权限',
      accent: '#A69BCB'
    },
    {
      id: 'notification',
      title: '通知提醒',
      detail: '用于每日报告、截止提醒和日程提醒推送。',
      status: '需要通知授权',
      accent: '#E99582'
    }
  ]

  private goHome(): void {
    router.replaceUrl({ url: 'pages/MainPage' })
  }

  @Builder
  private PermissionCard(item: PermissionItem) {
    Row() {
      Column()
        .width(10)
        .height(72)
        .borderRadius(5)
        .backgroundColor(item.accent)
      Column() {
        Text(item.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
        Text(item.detail)
          .fontSize(13)
          .fontColor('#686F6D')
          .lineHeight(18)
          .margin({ top: 6 })
        Text(item.status)
          .fontSize(12)
          .fontColor(item.accent)
          .margin({ top: 8 })
      }
      .layoutWeight(1)
      .margin({ left: 14 })
    }
    .padding(16)
    .margin({ left: 28, right: 28, bottom: 12 })
    .borderRadius(14)
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 8, color: '#12000000', offsetX: 0, offsetY: 4 })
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
        Text('权限说明')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Column() {
        Text('真机同步前')
          .fontSize(17)
          .fontColor('#FFFFFF')
        Text('启用日历、相册与通知权限')
          .fontSize(25)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .lineHeight(32)
          .margin({ top: 8 })
      }
      .width('86%')
      .padding(22)
      .borderRadius(18)
      .backgroundColor('#6CA6A3')

      Scroll() {
        Column() {
          ForEach(this.items, (item: PermissionItem) => {
            this.PermissionCard(item)
          }, (item: PermissionItem) => item.id)

          Button('我知道了')
            .width('86%')
            .height(46)
            .margin({ top: 8 })
            .backgroundColor('#6CA6A3')
            .borderRadius(14)
            .onClick(() => {
              this.statusText = '已确认权限说明，发布前请接入原生权限接口。'
            })

          Text(this.statusText)
            .fontSize(13)
            .fontColor('#5E908D')
            .width('86%')
            .margin({ top: 14, bottom: 24 })
        }
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}

