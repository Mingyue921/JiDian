import { Subtask } from '../data/model/Models'

@Component
export struct TimelineView {
  items: Subtask[] = []

  build() {
    Column() {
      ForEach(this.items, (item: Subtask) => {
        Row() {
          Column() {
            Text(item.completed ? '✓' : 'A3')
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor(item.completed ? '#FFFFFF' : '#6CA6A3')
              .width(30)
              .height(30)
              .textAlign(TextAlign.Center)
              .borderRadius(15)
              .backgroundColor(item.completed ? '#A69BCB' : '#FFFFFF')
              .border({ width: 2, color: item.completed ? '#A69BCB' : '#6CA6A3' })
            Column()
              .width(2)
              .height(38)
              .backgroundColor(item.completed ? '#A69BCB' : '#C7DAD7')
              .margin({ top: 3 })
          }
          .alignItems(HorizontalAlign.Center)
          Column() {
            Text(item.title)
              .fontSize(16)
              .fontWeight(FontWeight.Bold)
              .fontColor('#111111')
              .maxLines(2)
            Text(`Due ${item.deadline.substring(0, 10)} · ${item.estimatedMinutes} mins`)
              .fontSize(13)
              .fontColor('#686F6D')
              .margin({ top: 5 })
          }
          .layoutWeight(1)
          .padding(14)
          .margin({ left: 12, bottom: 10 })
          .borderRadius(10)
          .backgroundColor(item.completed ? '#E8E1F4' : '#FFFFFF')
          .shadow({ radius: 6, color: '#10000000', offsetX: 0, offsetY: 3 })
        }
      }, (item: Subtask) => item.id)
    }
    .width('100%')
  }
}
