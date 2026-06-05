@Component
export struct ProgressCard {
  title: string = ''
  progress: number = 0
  deadline: string = ''
  statusText: string = 'On track'

  build() {
    Column() {
      Row() {
        Stack() {
          Progress({ value: this.progress, type: ProgressType.Ring })
            .width(78)
            .height(78)
            .color('#FFFFFF')
            .backgroundColor('#8DB9B6')
          Text(`${this.progress}%`)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
        }
        .margin({ right: 18 })
        Column() {
          Text(`${this.progress}% Complete`)
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
          Text(`Due: ${this.deadline}`)
            .fontSize(17)
            .fontColor('#F8FFFF')
            .margin({ top: 8 })
        }
        .layoutWeight(1)
      }

      Text(this.title)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .maxLines(2)
        .margin({ top: 16 })
      Text(this.statusText)
        .fontSize(13)
        .fontColor('#F8FFFF')
        .maxLines(2)
        .margin({ top: 8 })
    }
    .padding(22)
    .borderRadius(18)
    .backgroundColor('#6CA6A3')
    .shadow({ radius: 14, color: '#24000000', offsetX: 0, offsetY: 8 })
  }
}
