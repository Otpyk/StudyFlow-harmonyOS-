@Component
export struct InsightsPage {
  @Builder
  dayBar(day: string, heightValue: number, isToday: boolean) {
    Column() {
      Column().width(20).height(heightValue)
        .backgroundColor(isToday ? '#55D8B4' : '#786BFF')
        .borderRadius(8).margin({ bottom: 8 });
      Text(day).fontSize(9).fontColor(isToday ? '#55D8B4' : '#91A0BD');
    }
    .layoutWeight(1).height(130).justifyContent(FlexAlign.End).alignItems(HorizontalAlign.Center);
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('YOUR PROGRESS').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#91A0BD');
          Text('学习分析').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#F5F7FC').margin({ top: 6 });
          Text('用数据看见每一点进步。').fontSize(12).fontColor('#AAB6CF').margin({ top: 8 });
        }.width('100%').alignItems(HorizontalAlign.Start)

        Row() {
          Column() {
            Text('0h 00m').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
            Text('本周学习时长').fontSize(10).fontColor('#AAB6CF').margin({ top: 5 });
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Column() {
            Text('0').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#55D8B4');
            Text('完成任务').fontSize(10).fontColor('#AAB6CF').margin({ top: 5 });
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Column() {
            Text('0%').fontSize(22).fontWeight(FontWeight.Bold).fontColor('#A99FFF');
            Text('完成率').fontSize(10).fontColor('#AAB6CF').margin({ top: 5 });
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        }.width('100%').padding(17).backgroundColor('#172238').borderRadius(18).margin({ top: 21 });

        Column() {
          Row() {
            Text('每周专注趋势').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#F2F5FC');
            Blank()
            Text('示意图').fontSize(9).fontColor('#8291AD');
          }.width('100%');
          Row() {
            this.dayBar('一', 35, false);
            this.dayBar('二', 57, false);
            this.dayBar('三', 45, false);
            this.dayBar('四', 82, true);
            this.dayBar('五', 28, false);
            this.dayBar('六', 49, false);
            this.dayBar('日', 20, false);
          }.width('100%').height(145).alignItems(VerticalAlign.Bottom).margin({ top: 15 });
        }.width('100%').padding(17).backgroundColor('#172238').borderRadius(18).margin({ top: 13 });

        Column() {
          Text('学习目标完成情况').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#F2F5FC');
          Row() {
            Text('每日学习目标').fontSize(11).fontColor('#AAB6CF');
            Blank()
            Text('0 / 120 分钟').fontSize(10).fontColor('#A99FFF');
          }.width('100%').margin({ top: 17 });
          Row() {
            Row().width('2%').height(8).backgroundColor('#786BFF').borderRadius(8);
          }.width('100%').height(8).backgroundColor('#303B55').borderRadius(8).margin({ top: 9 });
          Text('完成更多专注记录后，这里会自动生成真实学习统计。')
            .fontSize(10).fontColor('#8291AD').margin({ top: 13 });
        }.width('100%').padding(17).backgroundColor('#172238').borderRadius(18).margin({ top: 13, bottom: 16 });
      }
      .width('100%').padding({ left: 21, right: 21, top: 24, bottom: 25 });
    }
    .width('100%').height('100%').backgroundColor('#0B1020');
  }
}
