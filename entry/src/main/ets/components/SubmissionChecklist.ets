import { SubmissionItem } from '../data/mock/MockData'

@Component
export struct SubmissionChecklist {
  items: SubmissionItem[] = []

  private statusText(status: string): string {
    if (status === 'done') {
      return '已完成'
    }
    if (status === 'doing') {
      return '推进中'
    }
    if (status === 'risk') {
      return '有风险'
    }
    return '待开始'
  }

  private statusColor(status: string): string {
    if (status === 'done') {
      return '#16A34A'
    }
    if (status === 'doing') {
      return '#2F6BFF'
    }
    if (status === 'risk') {
      return '#B45309'
    }
    return '#7A7F87'
  }

  build() {
    Column() {
      ForEach(this.items, (item: SubmissionItem) => {
        Row() {
          Column() {
            Text(item.title)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1D2433')
              .maxLines(1)
            Text(`${item.owner} · ${item.dueDate}`)
              .fontSize(12)
              .fontColor('#7A7F87')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          Text(this.statusText(item.status))
            .fontSize(12)
            .fontColor(this.statusColor(item.status))
        }
        .padding({ top: 10, bottom: 10 })
        .borderWidth({ bottom: 1 })
        .borderColor('#EEF2F7')
      }, (item: SubmissionItem) => item.id)
    }
    .width('100%')
  }
}
