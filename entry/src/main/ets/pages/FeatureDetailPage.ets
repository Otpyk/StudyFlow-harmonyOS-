
@Component
export struct FeatureDetailPage {
  @Consume('navPathStack') navPathStack: NavPathStack;
  @Prop pageType: string = '详情';
  @Prop recordId: string = '';
  @Prop title: string = '';
  @Prop subtitle: string = '';
  @Prop description: string = '';

  build() {
    NavDestination() {
      Scroll() {
        Column() {
          Row() {
            Button('‹ 返回')
              .fontSize(12).fontColor('#D9D5FF').backgroundColor('#252447').borderRadius(12)
              .onClick(() => { this.navPathStack.pop(); });
            Blank();
            Text(this.pageType.toUpperCase()).fontSize(10).fontWeight(FontWeight.Bold).fontColor('#A99FFF');
          }.width('100%').margin({ bottom: 25 });

          Text('DETAIL VIEW').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#91A0BD');
          Text(this.title).fontSize(25).fontWeight(FontWeight.Bold).fontColor('#F5F7FC').margin({ top: 8 });
          Text(this.subtitle).fontSize(11).fontColor('#AAB6CF').margin({ top: 9 });

          Column() {
            Text('业务内容').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#E8ECF5');
            Text(this.description).fontSize(12).fontColor('#B2BED4').lineHeight(22).margin({ top: 12 });
          }.width('100%').padding(18).backgroundColor('#172238').borderRadius(18)
            .alignItems(HorizontalAlign.Start).margin({ top: 25 });

          Column() {
            Text('页面参数传递验证').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#E8ECF5');
            Text('Route ID').fontSize(10).fontColor('#8291AD').margin({ top: 13 });
            Text(this.recordId).fontSize(13).fontColor('#55D8B4').margin({ top: 5 });
            Text('当前页面由 NavPathStack.pushPath() 打开，详情页通过自定义路由映射接收参数。')
              .fontSize(10).fontColor('#98A7C2').lineHeight(18).margin({ top: 13 });
          }.width('100%').padding(18).backgroundColor('#202448').borderRadius(18)
            .alignItems(HorizontalAlign.Start).margin({ top: 13 });
        }
        .width('100%').padding({ left: 21, right: 21, top: 24, bottom: 30 });
      }
      .width('100%').height('100%').backgroundColor('#0B1020');
    }
    .hideTitleBar(true)
    .backgroundColor('#0B1020');
  }
}
