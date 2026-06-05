@Component
export struct TodayRecommendationCard {
  title: string = ''
  timeRange: string = ''
  reason: string = ''

  build() {
    Column() {
      Row() {
        Text('智能')
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
          .width(36)
          .height(36)
          .textAlign(TextAlign.Center)
          .borderRadius(18)
          .backgroundColor('#7BAAA7')
        Column() {
          Text(this.title)
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .maxLines(2)
          Text(this.timeRange)
            .fontSize(13)
            .fontColor('#F8FFFF')
            .margin({ top: 5 })
        }
        .layoutWeight(1)
        .margin({ left: 12 })
      }
      Text(this.reason)
        .fontSize(13)
        .fontColor('#F8FFFF')
        .lineHeight(19)
        .maxLines(3)
        .margin({ top: 12 })
    }
    .padding(16)
    .borderRadius(14)
    .backgroundColor('#6CA6A3')
    .shadow({ radius: 10, color: '#22000000', offsetX: 0, offsetY: 5 })
  }
}

