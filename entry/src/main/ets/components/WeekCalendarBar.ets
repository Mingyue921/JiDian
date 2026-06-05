import { WeekDate } from '../data/mock/MockData'

@Component
export struct WeekCalendarBar {
  @Prop selectedDate: string = ''
  @Prop dates: WeekDate[] = []
  onDateSelect: (date: string) => void = () => {}

  build() {
    Row() {
      ForEach(this.dates, (item: WeekDate) => {
        Column() {
          Text(item.weekday)
            .fontSize(11)
            .fontColor(this.selectedDate === item.date ? '#FFFFFF' : '#7F8583')
          Text(item.label)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.selectedDate === item.date ? '#FFFFFF' : '#111111')
            .margin({ top: 4 })
          Column()
            .width(6)
            .height(6)
            .borderRadius(3)
            .backgroundColor(this.selectedDate === item.date ? '#FFFFFF' : '#6CA6A3')
            .margin({ top: 4 })
        }
        .width(46)
        .height(70)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
        .borderRadius(13)
        .backgroundColor(this.selectedDate === item.date ? '#6CA6A3' : '#FFFFFF')
        .onClick(() => {
          this.onDateSelect(item.date)
        })
      }, (item: WeekDate) => item.date)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 28, right: 28, top: 8, bottom: 10 })
  }
}
