import { StudyTask } from '../models/StudyTask';
import { FocusSession } from '../models/FocusSession';
import { TaskRepository } from '../data/repositories/TaskRepository';
import { FocusRepository } from '../data/repositories/FocusRepository';
import { focusTimer } from '../services/FocusTimerService';

@Component
export struct FocusPage {
  onSwitchTab: (index: number) => void = (index: number) => {};
  @State mode: string = 'focus';
  @State state: string = 'idle';
  @State persistence: string = 'none';
  @State total: number = 1500;
  @State remaining: number = 1500;
  @State taskId: string = '';
  @State taskTitle: string = '';
  @State naturalEnd: boolean = false;
  @State editable: boolean = true;
  @State tasks: StudyTask[] = [];
  @State sessions: FocusSession[] = [];
  @State showTasks: boolean = false;
  @State taskError: string = '';
  @State historyError: string = '';
  @State historyLoading: boolean = false;
  private alive: boolean = false;
  private uiInterval: number = -1;
  private seenRevision: number = -1;

  aboutToAppear(): void {
    this.alive = true;
    this.syncView();
    this.loadTasks();
    this.uiInterval = setInterval(() => { this.syncView(); }, 250);
  }

  aboutToDisappear(): void {
    this.alive = false;
    if (this.uiInterval !== -1) {
      clearInterval(this.uiInterval);
      this.uiInterval = -1;
    }
  }

  private syncView(): void {
    focusTimer.refresh();
    this.mode = focusTimer.getMode();
    this.state = focusTimer.getState();
    this.persistence = focusTimer.getPersistence();
    this.total = focusTimer.getDurationSeconds();
    this.remaining = focusTimer.getRemainingSeconds();
    this.taskId = focusTimer.getTaskId();
    this.taskTitle = focusTimer.getTaskTitle();
    this.naturalEnd = focusTimer.isNaturalEnd();
    this.editable = focusTimer.canConfigure();
    const revision: number = focusTimer.getRevision();
    if (revision !== this.seenRevision && !this.historyLoading) {
      this.loadHistory();
    }
  }

  private async loadTasks(): Promise<void> {
    try {
      const tasks: StudyTask[] = await TaskRepository.getAll();
      if (this.alive) {
        this.tasks = tasks.filter((item: StudyTask) => item.status !== '已完成');
        this.taskError = '';
        if (focusTimer.canConfigure() && this.taskId.length > 0 &&
          !this.tasks.some((item: StudyTask) => item.id === this.taskId)) {
          focusTimer.configure(this.mode, this.total / 60, '', '');
          this.syncView();
        }
      }
    } catch (error) {
      if (this.alive) { this.taskError = '任务读取失败，请返回后重试。'; }
    }
  }

  private async loadHistory(): Promise<void> {
    if (this.historyLoading) { return; }
    this.historyLoading = true;
    this.seenRevision = focusTimer.getRevision();
    try {
      const items: FocusSession[] = await FocusRepository.getRecent();
      if (this.alive) {
        this.sessions = items;
        this.historyError = '';
      }
    } catch (error) {
      if (this.alive) { this.historyError = '记录读取失败，请刷新。'; }
    } finally {
      if (this.alive) { this.historyLoading = false; }
    }
  }

  private setMode(mode: string): void {
    focusTimer.configure(mode, mode === 'focus' ? 25 : 5, this.taskId, this.taskTitle);
    this.syncView();
  }

  private setMinutes(minutes: number): void {
    focusTimer.configure(this.mode, Math.max(1, Math.min(120, minutes)), this.taskId, this.taskTitle);
    this.syncView();
  }

  private chooseTask(id: string, title: string): void {
    focusTimer.configure(this.mode, this.total / 60, id, title);
    this.showTasks = false;
    this.syncView();
  }

  private primaryAction(): void {
    if (this.state === 'idle') {
      focusTimer.start();
      this.showTasks = false;
    } else if (this.state === 'running') {
      focusTimer.pause();
    } else if (this.state === 'paused') {
      focusTimer.resume();
    } else if (this.persistence === 'failed') {
      focusTimer.retrySave();
    } else if (this.editable) {
      focusTimer.configure(this.mode, this.total / 60, this.taskId, this.taskTitle);
    }
    this.syncView();
  }

  private actionText(): string {
    if (this.state === 'idle') { return '开始'; }
    if (this.state === 'running') { return '暂停'; }
    if (this.state === 'paused') { return '继续'; }
    if (this.persistence === 'saving') { return '保存中…'; }
    if (this.persistence === 'failed') { return '重试保存'; }
    return '新一轮';
  }

  private statusText(): string {
    if (this.state === 'running') { return '计时进行中'; }
    if (this.state === 'paused') { return '已暂停 · 暂停时间不计入学习'; }
    if (this.state === 'idle') { return '准备开始'; }
    if (this.persistence === 'saving') { return '正在保存专注记录'; }
    if (this.persistence === 'failed') { return '保存失败，请点击重试保存'; }
    if (this.persistence === 'saved') { return this.naturalEnd ? '专注完成 · 已保存' : '提前结束 · 已保存'; }
    return this.naturalEnd ? '休息完成' : '休息已结束';
  }

  private formatTime(seconds: number): string {
    const m: number = Math.floor(seconds / 60);
    const s: number = seconds % 60;
    return (m < 10 ? '0' : '') + m.toString() + ':' + (s < 10 ? '0' : '') + s.toString();
  }

  private formatDate(timestamp: number): string {
    const d = new Date(timestamp);
    const h: number = d.getHours();
    const m: number = d.getMinutes();
    return (d.getMonth() + 1).toString() + '/' + d.getDate().toString() + ' ' +
      (h < 10 ? '0' : '') + h.toString() + ':' + (m < 10 ? '0' : '') + m.toString();
  }

  @Builder
  sessionCard(item: FocusSession) {
    Row() {
      Column({ space: 5 }) {
        Text(item.taskId.length === 0 ? '自由专注' : (item.taskTitle.length > 0 ? item.taskTitle : '已删除任务'))
          .fontSize(13).fontWeight(FontWeight.Bold).fontColor('#F2F5FC').maxLines(2);
        Text(this.formatDate(item.endAt) + (item.completed ? ' · 完整专注' : ' · 提前结束'))
          .fontSize(10).fontColor('#AAB6CF');
      }.alignItems(HorizontalAlign.Start).layoutWeight(1);
      Text(item.durationMinutes === 0 ? '不足1分钟' : item.durationMinutes.toString() + ' min')
        .fontSize(14).fontWeight(FontWeight.Bold).fontColor('#55D8B4');
    }.width('100%').padding(13).backgroundColor('#172238').borderRadius(13);
  }

  build() {
    Scroll() {
      Column({ space: 15 }) {
        Column({ space: 6 }) {
          Text('DEEP WORK').fontSize(10).fontWeight(FontWeight.Bold).fontColor('#91A0BD');
          Text('专注时刻').fontSize(26).fontWeight(FontWeight.Bold).fontColor('#F5F7FC');
          Text('给自己一段不被打扰的时间。').fontSize(12).fontColor('#AAB6CF');
        }.width('100%').alignItems(HorizontalAlign.Start);

        Column({ space: 16 }) {
          Row({ space: 8 }) {
            Button('专注').layoutWeight(1).height(40).fontSize(12)
              .backgroundColor(this.mode === 'focus' ? '#786BFF' : '#29364F')
              .enabled(this.editable).onClick(() => { this.setMode('focus'); });
            Button('休息').layoutWeight(1).height(40).fontSize(12)
              .backgroundColor(this.mode === 'break' ? '#286A5B' : '#29364F')
              .enabled(this.editable).onClick(() => { this.setMode('break'); });
          }.width('100%');
          Stack({ alignContent: Alignment.Center }) {
            Progress({ value: this.total - this.remaining, total: this.total, type: ProgressType.Ring })
              .width(224).height(224).color(this.mode === 'focus' ? '#9587FF' : '#55D8B4')
              .backgroundColor('#303B55').style({ strokeWidth: 10 });
            Column({ space: 5 }) {
              Text(this.formatTime(this.remaining)).fontSize(43).fontWeight(FontWeight.Bold).fontColor('#FFFFFF');
              Text(this.mode === 'focus' ? 'FOCUS' : 'BREAK').fontSize(11).fontColor('#AAB6CF');
            }.alignItems(HorizontalAlign.Center);
          }.width(224).height(224);
          Text(this.statusText()).fontSize(12).fontColor(this.persistence === 'failed' ? '#FF9C9C' : '#C2CBE0');
          Row({ space: 8 }) {
            Button('−1 分').layoutWeight(1).height(36).fontSize(11).backgroundColor('#29364F')
              .enabled(this.editable && this.total > 60).onClick(() => { this.setMinutes(this.total / 60 - 1); });
            Button('1 分钟').layoutWeight(1).height(36).fontSize(11).backgroundColor('#29364F')
              .enabled(this.editable).onClick(() => { this.setMinutes(1); });
            Button('+1 分').layoutWeight(1).height(36).fontSize(11).backgroundColor('#29364F')
              .enabled(this.editable && this.total < 7200).onClick(() => { this.setMinutes(this.total / 60 + 1); });
          }.width('100%');
          Row({ space: 9 }) {
            Button(this.actionText()).layoutWeight(1).height(48).fontSize(15).fontWeight(FontWeight.Bold)
              .backgroundColor('#786BFF').enabled(this.persistence !== 'saving').onClick(() => { this.primaryAction(); });
            Button('结束').layoutWeight(1).height(48).fontSize(13).backgroundColor('#38435D')
              .enabled(this.state === 'running' || this.state === 'paused')
              .onClick(() => { focusTimer.finish(); this.syncView(); });
          }.width('100%');
        }.width('100%').padding(18).backgroundColor('#172238').borderRadius(24);

        Column({ space: 11 }) {
          Row() {
            Text('关联学习任务').fontSize(16).fontWeight(FontWeight.Bold).fontColor('#F5F7FC');
            Blank();
            Button(this.showTasks ? '收起' : '选择').height(32).fontSize(11).backgroundColor('#302D54')
              .enabled(this.editable && this.mode === 'focus')
              .onClick(() => { this.showTasks = !this.showTasks; });
          }.width('100%');
          Text(this.mode === 'break' ? '休息不计入专注记录' : (this.taskTitle.length > 0 ? this.taskTitle : '自由专注（未绑定任务）'))
            .width('100%').fontSize(13).fontColor('#DCE3F2');
          if (this.taskError.length > 0) {
            Text(this.taskError).fontSize(11).fontColor('#FF9C9C');
          }
          if (this.showTasks && this.editable && this.mode === 'focus') {
            Button('自由专注').width('100%').height(38).fontSize(12).backgroundColor('#29364F')
              .onClick(() => { this.chooseTask('', ''); });
            ForEach(this.tasks, (task: StudyTask) => {
              Button(task.title).width('100%').height(40).fontSize(12)
                .backgroundColor(task.id === this.taskId ? '#786BFF' : '#29364F')
                .onClick(() => { this.chooseTask(task.id, task.title); });
            }, (task: StudyTask) => task.id);
            if (this.tasks.length === 0) {
              Button('前往计划创建任务').width('100%').height(40).fontSize(12).backgroundColor('#29364F')
                .onClick(() => { this.onSwitchTab(1); });
            }
          }
        }.width('100%').padding(16).backgroundColor('#172238').borderRadius(18).alignItems(HorizontalAlign.Start);

        Row() {
          Text('专注记录').fontSize(18).fontWeight(FontWeight.Bold).fontColor('#F5F7FC');
          Blank();
          Button('刷新').height(32).fontSize(11).backgroundColor('#302D54').enabled(!this.historyLoading)
            .onClick(() => { this.loadHistory(); });
        }.width('100%');
        if (this.historyError.length > 0) {
          Text(this.historyError).fontSize(12).fontColor('#FF9C9C');
        } else if (this.historyLoading && this.sessions.length === 0) {
          Text('正在读取记录…').fontSize(12).fontColor('#AAB6CF');
        } else if (this.sessions.length === 0) {
          Text('还没有专注记录，开始你的第一轮专注吧。').fontSize(12).fontColor('#AAB6CF');
        } else {
          ForEach(this.sessions, (item: FocusSession) => {
            this.sessionCard(item);
          }, (item: FocusSession) => item.id);
        }
        Text('显示最近20条；统计按结束日期、实际完整专注分钟计算，休息不计入。')
          .fontSize(10).fontColor('#91A0BD').width('100%');
      }.width('100%').padding({ left: 21, right: 21, top: 24, bottom: 25 });
    }.width('100%').height('100%').backgroundColor('#0B1020');
  }
}
