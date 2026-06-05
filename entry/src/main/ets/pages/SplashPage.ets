import { router } from '@kit.ArkUI'

@Entry
@Component
struct SplashPage {
  private timerId: number = -1

  aboutToAppear(): void {
    this.timerId = setTimeout(() => {
      router.replaceUrl({ url: 'pages/AuthPage' })
    }, 2200)
  }

  aboutToDisappear(): void {
    if (this.timerId >= 0) {
      clearTimeout(this.timerId)
    }
  }

  @Builder
  private Atmosphere() {
    Stack() {
      Circle()
        .width(320)
        .height(320)
        .fill('#4DB7AE')
        .opacity(0.12)
        .blur(90)
        .position({ x: 250, y: 24 })

      Circle()
        .width(360)
        .height(360)
        .fill('#C4C2F0')
        .opacity(0.18)
        .blur(96)
        .position({ x: -120, y: 640 })

      Circle()
        .width(260)
        .height(260)
        .fill('#EEB9BD')
        .opacity(0.13)
        .blur(88)
        .position({ x: -80, y: 230 })
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  private BrandMark() {
    Column() {
      Stack() {
        Image($r('app.media.app_icon'))
          .width(142)
          .height(142)
          .borderRadius(32)
          .shadow({ radius: 24, color: '#1A2F6762', offsetX: 0, offsetY: 12 })
      }
      .width(224)
      .height(224)
      .borderRadius(52)
      .backgroundColor('#66FFFFFF')
      .border({ width: 1, color: '#AAFFFFFF' })
      .shadow({ radius: 42, color: '#142F6762', offsetX: 0, offsetY: 20 })

      Text('迹 点')
        .fontSize(30)
        .fontWeight(FontWeight.Bold)
        .fontColor('#2F6762')
        .margin({ top: 62 })

      Text('JI DIAN')
        .fontSize(26)
        .fontWeight(FontWeight.Bold)
        .fontColor('#7BA29E')
        .margin({ top: 14 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  @Builder
  private BottomCopy() {
    Column() {
      Text('连接日程与目标的智能点滴')
        .fontSize(19)
        .fontWeight(FontWeight.Medium)
        .fontColor('#6A7070')
        .letterSpacing(2)

      Row() {
        Circle()
          .width(8)
          .height(8)
          .fill('#B7C9C7')
        Circle()
          .width(8)
          .height(8)
          .fill('#C7D3D1')
          .margin({ left: 12 })
        Circle()
          .width(8)
          .height(8)
          .fill('#C7D3D1')
          .margin({ left: 12 })
      }
      .margin({ top: 38 })
    }
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      this.Atmosphere()

      Column() {
        Blank()
          .layoutWeight(1)

        this.BrandMark()

        Blank()
          .layoutWeight(1.05)

        Column() {
          this.BottomCopy()
        }
        .margin({ bottom: 68 })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F8FAFA')
  }
}
