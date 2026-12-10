
import { RoutePayload } from '../models/RoutePayload';

@Component
export struct HomePage {
  @Consume('navPathStack') navPathStack: NavPathStack;
  onSwitchTab: (index: number) => void = (index: number) => {};

  private openSettings(): void {
    this.navPathStack.pushPath({
      name: 'Settings',
      param: new RoutePayload('settings', '个人设置', 'StudyFlow 偏好设置', '设置页面路由已正常打开。')
    });
  }

  private openTaskDetail(): void {
    this.navPathStack.pushPath({
      name: 'TaskDetail',
      param: new RoutePayload(
        'TASK-001',
        '机器学习基础复习',
        '专业课程 · 高优先级 · 今天 20:00',
        '本任务用于复习机器学习的基本概念、监督学习与无监督学习的区别，以及常见模型的适用场景。后续阶段会将此示例数据替换为 RDB 中的真实任务记录。'
      )
    });
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('YOUR STUDY SPACE').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#92A1BE');
            Text('早上好，学习者').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#F5F7FC').margin({ top: 6 });
          }.alignItems(HorizontalAlign.Start)
          Blank()
          Button('⚙')
            .width(42).height(42).fontSize(18).fontColor('#D9D5FF')
            .backgroundColor('#252447').borderRadius(14)
            .onClick(() => { this.openSettings(); });
        }
        .width('100%').alignItems(VerticalAlign.Center).margin({ bottom: 22 })

        Column() {
          Row() {
            Text('TODAY FOCUS').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#C7C2FF');
            Blank()
            Text('12.10 · THU').fontSize(10).fontColor('#AAB6CF');
          }.width('100%')
          Text('让今天的每一分钟，').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#FFFFFF').margin({ top: 20 });
          Text('都有意义。').fontSize(23).fontWeight(FontWeight.Bold).fontColor('#A69AFF').margin({ top: 2 });
          Text('把计划变成行动，把努力沉淀为成长。').fontSize(12).fontColor('#C0CAE0').margin({ top: 12 });
          Row() {
            Column() {
              Text('120').fontSize(28).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
              Text('每日目标 / 分钟').fontSize(10).fontColor('#B7C2D9').margin({ top: 3 });
            }.alignItems(HorizontalAlign.Start)
            Blank()
            Button('开始专注  →')
              .height(42).fontSize(12).fontWeight(FontWeight.Bold).fontColor('#FFFFFF')
              .backgroundColor('#786BFF').borderRadius(13)
              .onClick(() => { this.onSwitchTab(2); });
          }.width('100%').alignItems(VerticalAlign.Center).margin({ top: 22 })
        }
        .width('100%').padding(20).backgroundColor('#252448').borderRadius(24)

        Row() {
          Column() {
            Text('0').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
            Text('今日专注分钟').fontSize(10).fontColor('#9EACC6').margin({ top: 5 });
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Column() {
            Text('0%').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#55D8B4');
            Text('任务完成率').fontSize(10).fontColor('#9EACC6').margin({ top: 5 });
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
          Column() {
            Text('01').fontSize(25).fontWeight(FontWeight.Bold).fontColor('#F2C27E');
            Text('连续学习天数').fontSize(10).fontColor('#9EACC6').margin({ top: 5 });
          }.alignItems(HorizontalAlign.Start).layoutWeight(1)
        }
        .width('100%').padding({ left: 17, right: 17, top: 19, bottom: 19 })
        .backgroundColor('#172238').borderRadius(19).margin({ top: 15 })

        Row() {
          Text('今日任务').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#F3F5FB');
          Blank()
          Text('查看计划  →').fontSize(11).fontColor('#A99FFF').onClick(() => { this.onSwitchTab(1); });
        }.width('100%').margin({ top: 27, bottom: 12 })

        Column() {
          Row() {
            Column() {
              Text('机器学习基础复习').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#F2F5FC');
              Text('专业课程 · 预计 45 分钟').fontSize(10).fontColor('#93A2BD').margin({ top: 5 });
            }.alignItems(HorizontalAlign.Start)
            Blank()
            Text('高优先级').fontSize(9).fontColor('#F0C27D')
              .backgroundColor('#44372D').padding({ left: 9, right: 9, top: 6, bottom: 6 }).borderRadius(10);
          }.width('100%')
          Row() {
            Text('查看任务详情').fontSize(10).fontColor('#A99FFF');
            Blank()
            Text('›').fontSize(20).fontColor('#A99FFF');
          }.width('100%').margin({ top: 14 })
        }
        .width('100%').padding(16).backgroundColor('#172238').borderRadius(17)
        .onClick(() => { this.openTaskDetail(); });

        Column() {
          Text('快速入口').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#F3F5FB');
          Row() {
            Column() {
              Text('◉').fontSize(22).fontColor('#8F83FF');
              Text('专注计时').fontSize(11).fontColor('#E5E9F3').margin({ top: 7 });
            }.layoutWeight(1).padding(13).backgroundColor('#202B43').borderRadius(15)
              .onClick(() => { this.onSwitchTab(2); });
            Column() {
              Text('▤').fontSize(22).fontColor('#55D8B4');
              Text('学习计划').fontSize(11).fontColor('#E5E9F3').margin({ top: 7 });
            }.layoutWeight(1).padding(13).backgroundColor('#202B43').borderRadius(15).margin({ left: 10 })
              .onClick(() => { this.onSwitchTab(1); });
            Column() {
              Text('▧').fontSize(22).fontColor('#F2C27E');
              Text('知识笔记').fontSize(11).fontColor('#E5E9F3').margin({ top: 7 });
            }.layoutWeight(1).padding(13).backgroundColor('#202B43').borderRadius(15).margin({ left: 10 })
              .onClick(() => { this.onSwitchTab(3); });
          }.width('100%').margin({ top: 13 })
        }
        .width('100%').alignItems(HorizontalAlign.Start).margin({ top: 25, bottom: 15 })
      }
      .width('100%').padding({ left: 21, right: 21, top: 24, bottom: 25 })
    }
    .width('100%').height('100%').backgroundColor('#0B1020')
  }
}
