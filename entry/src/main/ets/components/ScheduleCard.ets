@Component
export struct ScheduleCard {
  title: string = ''
  timeRange: string = ''
  tag: string = ''
  accent: string = '#2F6BFF'

  build() {
    Row() {
      Column()
        .width(6)
        .height(72)
        .borderRadius(4)
        .backgroundColor(this.accent)
      Checkbox()
        .select(false)
        .selectedColor(this.accent)
        .margin({ left: 12, right: 10 })
      Column() {
        Text(this.title)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor('#111111')
          .maxLines(2)
        Row() {
          Text(this.timeRange)
            .fontSize(13)
            .fontColor('#111111')
          Text(this.tag)
            .fontSize(12)
            .fontColor('#111111')
            .margin({ left: 10 })
            .padding({ left: 8, right: 8, top: 3, bottom: 3 })
            .borderRadius(9)
            .backgroundColor('#EFEAF7')
        }
        .margin({ top: 8 })
      }
      .layoutWeight(1)
      .margin({ left: 12 })
    }
    .padding({ left: 0, right: 16, top: 14, bottom: 14 })
    .margin({ left: 28, right: 28, bottom: 12 })
    .border({ width: 1, color: '#DCE8E5' })
    .borderRadius(10)
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 8, color: '#12000000', offsetX: 0, offsetY: 4 })
  }
}
