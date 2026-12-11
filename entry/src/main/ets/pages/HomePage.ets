import { BusinessError } from '@kit.BasicServicesKit';
import { RoutePayload } from '../models/RoutePayload';
import { StudyTask } from '../models/StudyTask';
import { TaskViewModel } from '../viewmodels/TaskViewModel';
import { SettingsRepository } from '../data/repositories/SettingsRepository';
import { FocusRepository } from '../data/repositories/FocusRepository';
import { focusTimer } from '../services/FocusTimerService';
import { QuoteCard } from '../components/QuoteCard';

@Component
export struct HomePage {
  @Consume('navPathStack')
  navPathStack: NavPathStack;

  onSwitchTab: (index: number) => void = (index: number) => {};

  @State totalTasks: number = 0;
  @State completedTasks: number = 0;
  @State goalMinutes: number = 120;
  @State nextTaskTitle: string = '正在读取任务...';
  @State nextTaskSubject: string = '';
  @State nextTaskId: string = '';
  @State nextTaskDescription: string = '';

  @State todayFocusText: string = '—';
  private viewModel: TaskViewModel = new TaskViewModel();
  private alive: boolean = false;
  private focusInterval: number = -1;
  private focusReading: boolean = false;
  private lastFocusRevision: number = -1;
  private lastFocusDay: string = '';

  aboutToAppear(): void {
    this.alive = true;
    this.loadSummary();
    this.refreshFocusSummary();
    this.focusInterval = setInterval(() => { this.refreshFocusSummary(); }, 1000);
  }

  aboutToDisappear(): void {
    this.alive = false;
    if (this.focusInterval !== -1) {
      clearInterval(this.focusInterval);
      this.focusInterval = -1;
    }
  }

  private async refreshFocusSummary(): Promise<void> {
    focusTimer.refresh();
    const revision: number = focusTimer.getRevision();
    const day: string = new Date().toDateString();
    if (this.focusReading || (revision === this.lastFocusRevision && day === this.lastFocusDay)) {
      return;
    }
    this.focusReading = true;
    this.lastFocusRevision = revision;
    this.lastFocusDay = day;
    try {
      const minutes: number = await FocusRepository.todayMinutes();
      if (this.alive) { this.todayFocusText = minutes.toString(); }
    } catch (error) {
      if (this.alive) { this.todayFocusText = '—'; }
    } finally {
      this.focusReading = false;
    }
  }

  private loadSummary(): void {
    try {
      this.goalMinutes = SettingsRepository.getDailyGoalMinutes();
    } catch (error) {
      this.goalMinutes = 120;
    }

    this.viewModel.getTasks()
      .then((items: StudyTask[]) => {
        if (!this.alive) { return; }
        this.totalTasks = items.length;
        this.completedTasks = items.filter((task: StudyTask) => task.status === '已完成').length;
        const pending = items.filter((task: StudyTask) => task.status !== '已完成');

        if (pending.length > 0) {
          this.nextTaskTitle = pending[0].title;
          this.nextTaskSubject = pending[0].subject;
          this.nextTaskId = pending[0].id;
          this.nextTaskDescription = pending[0].description;
        } else {
          this.nextTaskTitle = '暂无待完成任务';
          this.nextTaskSubject = '可以去学习计划中创建一个新目标';
          this.nextTaskId = '';
          this.nextTaskDescription = '';
        }
      })
      .catch((error: BusinessError) => {
        if (!this.alive) { return; }
        this.nextTaskTitle = '任务暂时无法读取';
        this.nextTaskSubject = '请检查数据库初始化状态';
      });
  }

  private getCompletionRate(): number {
    if (this.totalTasks === 0) {
      return 0;
    }
    return Math.round(this.completedTasks * 100 / this.totalTasks);
  }

  private openSettings(): void {
    this.navPathStack.pushPath({
      name: 'Settings',
      param: new RoutePayload('settings', '个人设置', 'StudyFlow 偏好设置', '每日学习目标和主题设置将在最终完善阶段开放。')
    });
  }

  private openTaskDetail(): void {
    if (this.nextTaskId.length === 0) {
      this.onSwitchTab(1);
      return;
    }
    this.navPathStack.pushPath({
      name: 'TaskDetail',
      param: new RoutePayload(
        this.nextTaskId,
        this.nextTaskTitle,
        this.nextTaskSubject,
        this.nextTaskDescription
      )
    });
  }

  build() {
    Scroll() {
      Column() {
        Row() {
          Column() {
            Text('YOUR STUDY SPACE')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#92A1BE')

            Text('学习者，你好')
              .fontSize(25)
              .fontWeight(FontWeight.Bold)
              .fontColor('#F5F7FC')
              .margin({ top: 6 })
          }
          .alignItems(HorizontalAlign.Start)

          Blank()

          Button('⚙')
            .width(42)
            .height(42)
            .fontSize(18)
            .fontColor('#D9D5FF')
            .backgroundColor('#252447')
            .borderRadius(14)
            .onClick(() => this.openSettings())
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
        .margin({ bottom: 22 })

        Column() {
          Row() {
            Text('TODAY FOCUS')
              .fontSize(10)
              .fontWeight(FontWeight.Bold)
              .fontColor('#C7C2FF')

            Blank()

            Text('STUDYFLOW')
              .fontSize(10)
              .fontColor('#AAB6CF')
          }
          .width('100%')

          Text('让今天的每一分钟，')
            .fontSize(23)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .margin({ top: 20 })

          Text('都有意义。')
            .fontSize(23)
            .fontWeight(FontWeight.Bold)
            .fontColor('#A69AFF')
            .margin({ top: 2 })

          Text('把计划变成行动，把努力沉淀为成长。')
            .fontSize(12)
            .fontColor('#C0CAE0')
            .margin({ top: 12 })

          Row() {
            Column() {
              Text(this.goalMinutes.toString())
                .fontSize(28)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')

              Text('每日目标 / 分钟')
                .fontSize(10)
                .fontColor('#B7C2D9')
                .margin({ top: 3 })
            }
            .alignItems(HorizontalAlign.Start)

            Blank()

            Button('开始专注  →')
              .height(42)
              .fontSize(12)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
              .backgroundColor('#786BFF')
              .borderRadius(13)
              .onClick(() => this.onSwitchTab(2))
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .margin({ top: 22 })
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#252448')
        .borderRadius(24)

        Row() {
          Column() {
            Text(this.todayFocusText)
              .fontSize(25)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Text('今日专注分钟')
              .fontSize(10)
              .fontColor('#9EACC6')
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Column() {
            Text(this.getCompletionRate().toString() + '%')
              .fontSize(25)
              .fontWeight(FontWeight.Bold)
              .fontColor('#55D8B4')
            Text('任务完成率')
              .fontSize(10)
              .fontColor('#9EACC6')
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Column() {
            Text(this.totalTasks.toString())
              .fontSize(25)
              .fontWeight(FontWeight.Bold)
              .fontColor('#F2C27E')
            Text('任务总数')
              .fontSize(10)
              .fontColor('#9EACC6')
              .margin({ top: 5 })
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')
        .padding({ left: 17, right: 17, top: 19, bottom: 19 })
        .backgroundColor('#172238')
        .borderRadius(19)
        .margin({ top: 15 })

        QuoteCard()

        Row() {
          Text('待完成任务')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F3F5FB')

          Blank()

          Text('查看计划  →')
            .fontSize(11)
            .fontColor('#A99FFF')
            .onClick(() => this.onSwitchTab(1))
        }
        .width('100%')
        .margin({ top: 27, bottom: 12 })

        Column() {
          Row() {
            Column() {
              Text(this.nextTaskTitle)
                .fontSize(13)
                .fontWeight(FontWeight.Bold)
                .fontColor('#F2F5FC')
                .maxLines(2)

              Text(this.nextTaskSubject)
                .fontSize(10)
                .fontColor('#93A2BD')
                .margin({ top: 5 })
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('下一项')
              .fontSize(9)
              .fontColor('#F0C27D')
              .backgroundColor('#44372D')
              .padding({ left: 9, right: 9, top: 6, bottom: 6 })
              .borderRadius(10)
          }
          .width('100%')

          Row() {
            Text('查看任务详情')
              .fontSize(10)
              .fontColor('#A99FFF')

            Blank()

            Text('›')
              .fontSize(20)
              .fontColor('#A99FFF')
          }
          .width('100%')
          .margin({ top: 14 })
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#172238')
        .borderRadius(17)
        .onClick(() => this.openTaskDetail())

        Column() {
          Text('快速入口')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F3F5FB')

          Row() {
            Column() {
              Text('◉')
                .fontSize(22)
                .fontColor('#8F83FF')
              Text('专注计时')
                .fontSize(11)
                .fontColor('#E5E9F3')
                .margin({ top: 7 })
            }
            .layoutWeight(1)
            .padding(13)
            .backgroundColor('#202B43')
            .borderRadius(15)
            .onClick(() => this.onSwitchTab(2))

            Column() {
              Text('▤')
                .fontSize(22)
                .fontColor('#55D8B4')
              Text('学习计划')
                .fontSize(11)
                .fontColor('#E5E9F3')
                .margin({ top: 7 })
            }
            .layoutWeight(1)
            .padding(13)
            .backgroundColor('#202B43')
            .borderRadius(15)
            .margin({ left: 10 })
            .onClick(() => this.onSwitchTab(1))

            Column() {
              Text('▧')
                .fontSize(22)
                .fontColor('#F2C27E')
              Text('知识笔记')
                .fontSize(11)
                .fontColor('#E5E9F3')
                .margin({ top: 7 })
            }
            .layoutWeight(1)
            .padding(13)
            .backgroundColor('#202B43')
            .borderRadius(15)
            .margin({ left: 10 })
            .onClick(() => this.onSwitchTab(3))
          }
          .width('100%')
          .margin({ top: 13 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
        .margin({ top: 25, bottom: 15 })
      }
      .width('100%')
      .padding({ left: 21, right: 21, top: 24, bottom: 25 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0B1020')
  }
}
