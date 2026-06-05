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
  @State statusText: string = 'Connect device permissions before using screenshot import, reminders and system calendar sync.'

  private items: PermissionItem[] = [
    {
      id: 'photo',
      title: 'Photos / Screenshot',
      detail: 'Used to pick screenshots and upload them to AI recognition.',
      status: 'Need Photo Picker integration',
      accent: '#6CA6A3'
    },
    {
      id: 'calendar',
      title: 'System Calendar',
      detail: 'Used to create, update and delete events in the phone calendar.',
      status: 'Need Calendar Kit permission',
      accent: '#A69BCB'
    },
    {
      id: 'notification',
      title: 'Notifications',
      detail: 'Used for daily report, DDL warning and event reminder push.',
      status: 'Need notification authorization',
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
        Text('Permission Guide')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .layoutWeight(1)
      }
      .padding({ left: 24, right: 24, top: 30, bottom: 12 })

      Column() {
        Text('Before real-device sync')
          .fontSize(17)
          .fontColor('#FFFFFF')
        Text('Enable calendar, photo and notification permissions')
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

          Button('I understand')
            .width('86%')
            .height(46)
            .margin({ top: 8 })
            .backgroundColor('#6CA6A3')
            .borderRadius(14)
            .onClick(() => {
              this.statusText = 'Permission guide acknowledged. Connect native permission APIs in EntryAbility before release.'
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
