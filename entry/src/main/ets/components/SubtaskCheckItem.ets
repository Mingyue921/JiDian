@Component
export struct SubtaskCheckItem {
  @Prop title: string = ''
  @Prop deadline: string = ''
  @Prop minutes: number = 0
  @Prop completed: boolean = false
  onChecked: (checked: boolean) => void = () => {}

  build() {
    Row() {
      Column()
        .width(5)
        .height(70)
        .borderRadius(4)
        .backgroundColor(this.completed ? '#A69BCB' : '#6CA6A3')
      Checkbox()
        .select(this.completed)
        .selectedColor('#6CA6A3')
        .margin({ left: 14, right: 12 })
        .onChange((checked: boolean) => {
          this.onChecked(checked)
        })
      Column() {
        Text(this.title)
          .fontSize(17)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.completed ? '#7F8583' : '#111111')
          .decoration({ type: this.completed ? TextDecorationType.LineThrough : TextDecorationType.None })
          .maxLines(2)
        Text(`Due ${this.deadline} · ${this.minutes} mins`)
          .fontSize(13)
          .fontColor('#686F6D')
          .margin({ top: 6 })
      }
      .layoutWeight(1)
    }
    .padding({ left: 0, right: 16, top: 12, bottom: 12 })
    .margin({ left: 28, right: 28, bottom: 12 })
    .border({ width: 1, color: '#DCE8E5' })
    .borderRadius(10)
    .backgroundColor('#FFFFFF')
    .shadow({ radius: 7, color: '#10000000', offsetX: 0, offsetY: 3 })
  }
}
