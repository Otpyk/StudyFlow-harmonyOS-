
import { RoutePayload } from '../models/RoutePayload';

@Component
export struct PlanPage {
  @Consume('navPathStack') navPathStack: NavPathStack;

  @Builder
  taskCard(id: string, title: string, subject: string, priority: string, status: string, description: string) {
    Column() {
      Row() {
        Column() {
          Text(title).fontSize(14).fontWeight(FontWeight.Bold).fontColor('#F2F5FC');
          Text(subject).fontSize(10).fontColor('#92A1BE').margin({ top: 5 });
        }.alignItems(HorizontalAlign.Start)
        Blank()
        Text(priority).fontSize(9).fontColor('#F0C27D')
          .backgroundColor('#44372D').padding({ left: 9, right: 9, top: 6, bottom: 6 }).borderRadius(10);
      }.width('100%')
      Text(description).fontSize(11).fontColor('#AAB6CF').maxLines(2).margin({ top: 13 });
      Row() {
        Text(status).fontSize(10).fontColor('#62D9B7');
        Blank()
        Text('查看详情  →').fontSize(10).fontColor('#A99FFF');
      }.width('100%').margin({ top: 14 });
    }
    .width('100%').padding(16).backgroundColor('#172238').borderRadius(17).margin({ top: 11 })
    .onClick(() => {
      this.navPathStack.pushPath({
        name: 'TaskDetail',
        param: new RoutePayload(id, title, subject + ' · ' + priority, description)
      });
    });
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('PLAN YOUR DAY').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#91A0BD');
          Text('学习计划').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#F5F7FC').margin({ top: 6 });
          Text('把目标拆解成今天可以完成的小事。').fontSize(12).fontColor('#AAB6CF').margin({ top: 8 });
        }.width('100%').alignItems(HorizontalAlign.Start).margin({ bottom: 20 })

        Row() {
          Column() {
            Text('03').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
            Text('全部任务').fontSize(10).fontColor('#AAB6CF').margin({ top: 4 });
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Column() {
            Text('02').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#55D8B4');
            Text('待完成').fontSize(10).fontColor('#AAB6CF').margin({ top: 4 });
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
          Column() {
            Text('01').fontSize(24).fontWeight(FontWeight.Bold).fontColor('#A99FFF');
            Text('已完成').fontSize(10).fontColor('#AAB6CF').margin({ top: 4 });
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        }.width('100%').padding(17).backgroundColor('#172238').borderRadius(18)

        Row() {
          Text('任务列表').fontSize(17).fontWeight(FontWeight.Bold).fontColor('#F3F5FB');
          Blank()
          Text('示例数据').fontSize(10).fontColor('#8291AD');
        }.width('100%').margin({ top: 25, bottom: 12 })

        this.taskCard('TASK-001', '机器学习基础复习', '专业课程 · 今天 20:00', '高优先级', '待完成', '复习监督学习、无监督学习、模型训练与评估的基础知识。');
        this.taskCard('TASK-002', '鸿蒙开发实验整理', '移动互联网开发 · 今天 21:00', '中优先级', '进行中', '整理 Stage 模型、ArkTS 页面路由和组件状态管理相关内容。');
        this.taskCard('TASK-003', '数据结构算法回顾', '专业基础课 · 明天 10:00', '普通', '待完成', '回顾图的遍历、最短路径以及最小生成树算法。');

        Column() {
          Text('下一步').fontSize(13).fontWeight(FontWeight.Bold).fontColor('#E7EAF3');
          Text('第三阶段将接入 RDB 数据库，把这里的示例任务替换为可新增、编辑、删除和查询的真实数据。')
            .fontSize(11).fontColor('#98A7C2').margin({ top: 7 });
        }.width('100%').padding(15).backgroundColor('#202448').borderRadius(16).margin({ top: 18, bottom: 16 });
      }
      .width('100%').padding({ left: 21, right: 21, top: 24, bottom: 25 });
    }
    .width('100%').height('100%').backgroundColor('#0B1020');
  }
}
