import { router } from '@kit.ArkUI'
import { AuthData, backendApi } from '../data/api/BackendApi'
import { sessionStore } from '../data/session/SessionStore'

interface ApiEnvelope<T> {
  code: number
  message: string
  data: T
}

@Entry
@Component
struct AuthPage {
  @State mode: string = 'login'
  @State phone: string = ''
  @State password: string = ''
  @State nickname: string = ''
  @State statusText: string = '登录后同步日程、提醒与智能导入结果。'

  private async submit(): Promise<void> {
    try {
      this.statusText = this.mode === 'login' ? '正在登录...' : '正在创建账号...'
      const response = this.mode === 'login'
        ? await backendApi.login({ phone: this.phone, password: this.password })
        : await backendApi.register({ phone: this.phone, password: this.password, nickname: this.nickname })
      const envelope = JSON.parse(response.body) as ApiEnvelope<AuthData>
      sessionStore.setSession(envelope.data.token, envelope.data.user)
      backendApi.setToken(envelope.data.token)
      this.statusText = '登录成功'
      router.replaceUrl({ url: 'pages/MainPage' })
    } catch (error) {
      const message = error instanceof Error ? error.message : String(error)
      this.statusText = `${this.mode === 'login' ? '登录' : '注册'}失败：${message}`
    }
  }

  @Builder
  private Field(label: string, placeholder: string, value: string, onChanged: (value: string) => void) {
    Column() {
      Text(label)
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
      TextInput({ text: value, placeholder: placeholder })
        .height(46)
        .margin({ top: 8 })
        .backgroundColor('#F8FBFA')
        .border({ width: 1, color: '#DCE8E5' })
        .borderRadius(10)
        .onChange(onChanged)
    }
    .margin({ bottom: 16 })
  }

  @Builder
  private PasswordField() {
    Column() {
      Text('密码')
        .fontSize(14)
        .fontWeight(FontWeight.Bold)
        .fontColor('#111111')
      Row() {
        TextInput({ text: this.password, placeholder: '请输入密码' })
          .layoutWeight(1)
          .height(46)
          .backgroundColor('#F8FBFA')
          .type(InputType.Password)
          .onChange((value: string) => {
            this.password = value
          })
      }
      .height(46)
      .margin({ top: 8 })
      .backgroundColor('#F8FBFA')
      .border({ width: 1, color: '#DCE8E5' })
      .borderRadius(10)
    }
    .margin({ bottom: 16 })
  }

  build() {
    Column() {
      Blank()
        .height(36)

      Column() {
        Text('迹点')
          .fontSize(34)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
        Text(this.mode === 'login' ? '登录' : '注册')
          .fontSize(18)
          .fontColor('#5E908D')
          .margin({ top: 8 })
      }
      .width('86%')
      .padding(24)
      .borderRadius(18)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 14, color: '#16000000', offsetX: 0, offsetY: 8 })

      Column() {
        if (this.mode === 'register') {
          this.Field('昵称', '请输入昵称', this.nickname, (value: string) => {
            this.nickname = value
          })
        }
        this.Field('手机号', '请输入手机号', this.phone, (value: string) => {
          this.phone = value
        })
        this.PasswordField()
        Button(this.mode === 'login' ? '登录' : '创建账号')
          .width('100%')
          .height(48)
          .backgroundColor('#6CA6A3')
          .borderRadius(14)
          .onClick(() => {
            this.submit()
          })
        Button(this.mode === 'login' ? '去注册' : '去登录')
          .width('100%')
          .height(44)
          .margin({ top: 10 })
          .backgroundColor('#A69BCB')
          .borderRadius(14)
          .onClick(() => {
            this.mode = this.mode === 'login' ? 'register' : 'login'
          })
      }
      .width('86%')
      .padding(18)
      .margin({ top: 18 })
      .borderRadius(18)
      .backgroundColor('#FFFFFF')

      Text(this.statusText)
        .fontSize(13)
        .fontColor(this.statusText.indexOf('失败') >= 0 ? '#B45309' : '#5E908D')
        .width('86%')
        .margin({ top: 14 })

      Blank()
        .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#EEF8F4')
  }
}
