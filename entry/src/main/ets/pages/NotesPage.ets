
import { RoutePayload } from '../models/RoutePayload';

@Component
export struct NotesPage {
  @Consume('navPathStack') navPathStack: NavPathStack;

  @Builder
  noteCard(id: string, title: string, category: string, excerpt: string, dateText: string) {
    Column() {
      Row() {
        Text(category).fontSize(9).fontColor('#A99FFF')
          .backgroundColor('#302D54').padding({ left: 9, right: 9, top: 6, bottom: 6 }).borderRadius(9);
        Blank()
        Text(dateText).fontSize(9).fontColor('#8291AD');
      }.width('100%');
      Text(title).fontSize(15).fontWeight(FontWeight.Bold).fontColor('#F2F5FC').margin({ top: 13 });
      Text(excerpt).fontSize(11).fontColor('#AAB6CF').maxLines(2).margin({ top: 8 });
      Row() {
        Text('打开笔记').fontSize(10).fontColor('#A99FFF');
        Blank()
        Text('→').fontSize(14).fontColor('#A99FFF');
      }.width('100%').margin({ top: 13 });
    }
    .width('100%').padding(16).backgroundColor('#172238').borderRadius(17).margin({ top: 12 })
    .onClick(() => {
      this.navPathStack.pushPath({
        name: 'NoteDetail',
        param: new RoutePayload(id, title, category + ' · ' + dateText, excerpt)
      });
    });
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('KNOWLEDGE SPACE').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#91A0BD');
          Text('知识笔记').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#F5F7FC').margin({ top: 6 });
          Text('记录灵感，让知识留下来。').fontSize(12).fontColor('#AAB6CF').margin({ top: 8 });
        }.width('100%').alignItems(HorizontalAlign.Start)

        Row() {
          Text('⌕').fontSize(21).fontColor('#91A0BD');
          Text('搜索笔记标题或内容').fontSize(11).fontColor('#8291AD').margin({ left: 10 });
          Blank()
          Text('⌘').fontSize(16).fontColor('#A99FFF');
        }.width('100%').padding(14).backgroundColor('#172238').borderRadius(14).margin({ top: 21 });

        Row() {
          Text('最近更新').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#F2F5FC');
          Blank()
          Text('02 条笔记').fontSize(10).fontColor('#8291AD');
        }.width('100%').margin({ top: 24, bottom: 12 });

        this.noteCard('NOTE-001', '神经网络基础概念', '机器学习', '神经网络由输入层、隐藏层和输出层构成，通过前向传播计算结果，并利用反向传播更新权重。', '今天 09:30');
        this.noteCard('NOTE-002', 'HarmonyOS Stage 模型', '鸿蒙开发', 'Stage 模型以 AbilityStage、UIAbility、WindowStage 等组件组织应用，适合现代多设备应用开发。', '昨天 21:10');

        Column() {
          Text('笔记管理').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#E7EAF3');
          Text('当前展示的是页面布局阶段的示例笔记。后续将补充笔记编辑、搜索和本地数据读写。')
            .fontSize(11).fontColor('#98A7C2').margin({ top: 7 });
        }.width('100%').padding(15).backgroundColor('#202448').borderRadius(16).margin({ top: 18, bottom: 16 });
      }
      .width('100%').padding({ left: 21, right: 21, top: 24, bottom: 25 });
    }
    .width('100%').height('100%').backgroundColor('#0B1020');
  }
}
