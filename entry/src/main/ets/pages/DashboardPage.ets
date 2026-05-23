import { demoLongEvents, demoSubtasks } from '../mock-data'
@Component
struct ProgressRing {
  @Prop value: number = 29
  build() {
    Column() {
      Text(`${this.value}%`)
        .fontSize(28)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1D2433')
      Text('总进度')
        .fontSize(12)
        .fontColor('#7A7F87')
    }
    .width(120)
    .height(120)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .borderRadius(60)
    .backgroundColor('#EEF4FF')
  }
}
@Entry
@Component
struct DashboardPage {
  build() {
    Column() {
      Text('目标看板')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#1D2433')
        .padding({ left: 16, right: 16, top: 20, bottom: 12 })
      Row() {
        ProgressRing({ value: demoLongEvents[0].progress })
        Column() {
          Text(demoLongEvents[0].title)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1D2433')
            .maxLines(2)
          Text(`截止：${demoLongEvents[0].deadline}`)
            .fontSize(12)
            .fontColor('#7A7F87')
            .margin({ top: 6 })
          Text('当前状态：正常推进')
            .fontSize(12)
            .fontColor('#16A34A')
            .margin({ top: 6 })
        }
        .layoutWeight(1)
        .margin({ left: 16 })
      }
      .padding(16)
      .margin({ left: 16, right: 16 })
      .borderRadius(12)
      .backgroundColor('#FFFFFF')
      .shadow({ radius: 6, color: '#12000000', offsetX: 0, offsetY: 2 })
      Text('子任务')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1D2433')
        .padding({ left: 16, right: 16, top: 16, bottom: 8 })
      ForEach(demoSubtasks, (item) => {
        Row() {
          Column() {
            Text(item.title)
              .fontSize(14)
              .fontColor('#1D2433')
              .maxLines(2)
            Text(`截止 ${item.deadline.substring(0, 10)} · ${item.estimatedMinutes} 分钟`)
              .fontSize(12)
              .fontColor('#7A7F87')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          Text(item.completed ? '已完成' : '待办')
            .fontSize(12)
            .fontColor(item.completed ? '#16A34A' : '#2F6BFF')
        }
        .padding(16)
        .margin({ left: 16, right: 16, bottom: 12 })
        .borderRadius(12)
        .backgroundColor('#FFFFFF')
      }, (item) => item.id)
      Blank().layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F8FC')
  }
}