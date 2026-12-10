@Component
export struct FocusPage {
  onSwitchTab: (index: number) => void = (index: number) => {};

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('DEEP WORK').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#91A0BD');
          Text('专注时刻').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#F5F7FC').margin({ top: 6 });
          Text('给自己一段不被打扰的时间。').fontSize(12).fontColor('#AAB6CF').margin({ top: 8 });
        }.width('100%').alignItems(HorizontalAlign.Start)

        Column() {
          Text('FOCUS SESSION').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#AAB6CF');
          Column() {
            Text('25:00').fontSize(43).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
            Text('专注时间').fontSize(11).fontColor('#AAB6CF').margin({ top: 5 });
          }
          .width(224).height(224).justifyContent(FlexAlign.Center).alignItems(HorizontalAlign.Center)
          .backgroundColor('#172238').border({ width: 9, color: '#786BFF' }).borderRadius(112)
          .margin({ top: 25, bottom: 22 });
          Text('专注 · 休息 · 再出发').fontSize(12).fontColor('#C2CBE0');
          Text('当前为界面预览，计时逻辑将在第四阶段实现。').fontSize(10).fontColor('#8291AD').margin({ top: 8 });
        }
        .width('100%').padding({ top: 24, bottom: 25 }).backgroundColor('#172238')
        .borderRadius(24).alignItems(HorizontalAlign.Center).margin({ top: 22 });

        Column() {
          Text('当前学习任务').fontSize(15).fontWeight(FontWeight.Bold).fontColor('#F2F5FC');
          Row() {
            Column() {
              Text('尚未选择任务').fontSize(13).fontWeight(FontWeight.Medium).fontColor('#DCE3F2');
              Text('先从学习计划中选择一个目标').fontSize(10).fontColor('#91A0BD').margin({ top: 5 });
            }.alignItems(HorizontalAlign.Start)
            Blank()
            Text('＋').fontSize(23).fontColor('#A99FFF');
          }.width('100%').padding(15).backgroundColor('#202B43').borderRadius(15).margin({ top: 12 });
          Button('前往学习计划选择任务')
            .width('100%').height(46).fontSize(12).fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF').backgroundColor('#786BFF').borderRadius(14).margin({ top: 15 })
            .onClick(() => { this.onSwitchTab(1); });
        }.width('100%').alignItems(HorizontalAlign.Start).margin({ top: 23, bottom: 18 });
      }
      .width('100%').padding({ left: 21, right: 21, top: 24, bottom: 25 });
    }
    .width('100%').height('100%').backgroundColor('#0B1020');
  }
}
