import { QuoteResult, quoteService } from '../data/remote/QuoteService';

@Component
export struct QuoteCard {
  @State text: string = '把大目标拆成今天能够完成的一小步。';
  @State source: string = '拾光 · 本地文案';
  @State status: string = '准备获取';
  @State loading: boolean = false;
  private alive: boolean = false;

  aboutToAppear(): void {
    this.alive = true;
    this.refresh(false);
  }

  aboutToDisappear(): void { this.alive = false; }

  private async refresh(force: boolean): Promise<void> {
    if (this.loading) { return; }
    this.loading = true;
    this.status = '正在获取…';
    try {
      const result: QuoteResult = await quoteService.getQuote(force);
      if (this.alive) {
        this.text = result.text;
        this.status = result.status;
        this.source = result.source;
      }
    } catch (error) {
      if (this.alive) { this.status = '网络请求异常 · 保留当前文案'; }
    } finally {
      if (this.alive) { this.loading = false; }
    }
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Text('每日灵感').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#F4F6FC');
        Blank();
        Button(this.loading ? '获取中…' : '刷新')
          .fontSize(11).height(32).fontColor('#DDD9FF').backgroundColor('#302D54')
          .enabled(!this.loading).onClick(() => { this.refresh(true); });
      }.width('100%')
      Text('「' + this.text + '」').width('100%').fontSize(15).fontColor('#E9E5FF').lineHeight(24);
      Text(this.source).width('100%').fontSize(10).fontColor('#A99FFF');
      Text(this.status).width('100%').fontSize(10).fontColor('#AAB6CF');
    }
    .width('100%').padding(17).backgroundColor('#202448').borderRadius(18)
    .alignItems(HorizontalAlign.Start).margin({ top: 15 });
  }
}
