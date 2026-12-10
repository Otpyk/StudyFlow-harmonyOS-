import { BusinessError } from '@kit.BasicServicesKit';
import { StudyTask } from '../models/StudyTask';
import { RoutePayload } from '../models/RoutePayload';
import { TaskViewModel } from '../viewmodels/TaskViewModel';

@Component
export struct PlanPage {
  @Consume('navPathStack')
  navPathStack: NavPathStack;

  @State tasks: StudyTask[] = [];
  @State isLoading: boolean = false;
  @State showEditor: boolean = false;
  @State errorText: string = '';
  @State searchText: string = '';
  @State statusFilter: string = '全部';

  @State editingId: string = '';
  @State titleInput: string = '';
  @State subjectInput: string = '';
  @State priorityInput: string = '普通';
  @State taskStatusInput: string = '待完成';
  @State dueAtInput: string = '';
  @State descriptionInput: string = '';
  @State editingCreatedAt: number = 0;

  private viewModel: TaskViewModel = new TaskViewModel();

  aboutToAppear(): void {
    this.loadTasks();
  }

  private loadTasks(): void {
    this.isLoading = true;
    this.viewModel.getTasks()
      .then((items: StudyTask[]) => {
        this.tasks = items;
        this.errorText = '';
        this.isLoading = false;
      })
      .catch((error: BusinessError) => {
        this.errorText = '任务读取失败：' + error.message;
        this.isLoading = false;
      });
  }

  private getFilteredTasks(): StudyTask[] {
    const keyword = this.searchText.trim().toLowerCase();
    return this.tasks.filter((task: StudyTask) => {
      const matchesStatus = this.statusFilter === '全部' ||
        (this.statusFilter === '已完成' ? task.status === '已完成' : task.status !== '已完成');
      const matchesKeyword = keyword.length === 0 ||
        task.title.toLowerCase().includes(keyword) ||
        task.subject.toLowerCase().includes(keyword);
      return matchesStatus && matchesKeyword;
    });
  }

  private openEditor(task?: StudyTask): void {
    this.errorText = '';
    if (task !== undefined) {
      this.editingId = task.id;
      this.titleInput = task.title;
      this.subjectInput = task.subject;
      this.priorityInput = task.priority;
      this.taskStatusInput = task.status;
      this.dueAtInput = task.dueAt;
      this.descriptionInput = task.description;
      this.editingCreatedAt = task.createdAt;
    } else {
      this.editingId = '';
      this.titleInput = '';
      this.subjectInput = '';
      this.priorityInput = '普通';
      this.taskStatusInput = '待完成';
      this.dueAtInput = '';
      this.descriptionInput = '';
      this.editingCreatedAt = Date.now();
    }
    this.showEditor = true;
  }

  private saveTask(): void {
    const title = this.titleInput.trim();
    if (title.length === 0) {
      this.errorText = '请先填写任务名称。';
      return;
    }

    const now = Date.now();
    const id = this.editingId.length > 0 ? this.editingId : 'TASK-' + now.toString();
    const task = new StudyTask(
      id,
      title,
      this.subjectInput.trim(),
      this.priorityInput,
      this.taskStatusInput,
      this.dueAtInput.trim(),
      this.descriptionInput.trim(),
      this.editingCreatedAt,
      now
    );

    const savePromise = this.editingId.length > 0
      ? this.viewModel.updateTask(task)
      : this.viewModel.createTask(task);

    savePromise
      .then(() => {
        this.showEditor = false;
        this.errorText = '';
        this.loadTasks();
      })
      .catch((error: BusinessError) => {
        this.errorText = '保存失败：' + error.message;
      });
  }

  private removeTask(id: string): void {
    this.viewModel.deleteTask(id)
      .then(() => this.loadTasks())
      .catch((error: BusinessError) => {
        this.errorText = '删除失败：' + error.message;
      });
  }

  private toggleTask(task: StudyTask): void {
    const nextStatus = task.status === '已完成' ? '待完成' : '已完成';
    this.viewModel.updateStatus(task.id, nextStatus)
      .then(() => this.loadTasks())
      .catch((error: BusinessError) => {
        this.errorText = '状态更新失败：' + error.message;
      });
  }

  private openDetail(task: StudyTask): void {
    this.navPathStack.pushPath({
      name: 'TaskDetail',
      param: new RoutePayload(
        task.id,
        task.title,
        task.subject + ' · ' + task.priority,
        task.description
      )
    });
  }

  @Builder
  filterChip(label: string) {
    Text(label)
      .fontSize(10)
      .fontColor(this.statusFilter === label ? '#FFFFFF' : '#AAB6CF')
      .backgroundColor(this.statusFilter === label ? '#786BFF' : '#202B43')
      .padding({ left: 12, right: 12, top: 8, bottom: 8 })
      .borderRadius(12)
      .onClick(() => {
        this.statusFilter = label;
      });
  }

  @Builder
  taskCard(task: StudyTask) {
    Column() {
      Row() {
        Column() {
          Text(task.title)
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F2F5FC')
            .maxLines(2)

          Text(task.subject.length > 0 ? task.subject : '未分类')
            .fontSize(10)
            .fontColor('#92A1BE')
            .margin({ top: 5 })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(task.priority)
          .fontSize(9)
          .fontColor('#F0C27D')
          .backgroundColor('#44372D')
          .padding({ left: 9, right: 9, top: 6, bottom: 6 })
          .borderRadius(10)
      }
      .width('100%')

      Text(task.description.length > 0 ? task.description : '暂未填写任务说明')
        .fontSize(11)
        .fontColor('#AAB6CF')
        .maxLines(2)
        .margin({ top: 12 })

      Row() {
        Text(task.status)
          .fontSize(10)
          .fontColor(task.status === '已完成' ? '#55D8B4' : '#A99FFF')

        Blank()

        Text(task.dueAt.length > 0 ? task.dueAt : '待安排')
          .fontSize(9)
          .fontColor('#8291AD')
      }
      .width('100%')
      .margin({ top: 12 })

      Row() {
        Button('详情')
          .fontSize(10)
          .fontColor('#D9D5FF')
          .backgroundColor('#302D54')
          .borderRadius(10)
          .onClick(() => this.openDetail(task))

        Button('编辑')
          .fontSize(10)
          .fontColor('#DCE3F2')
          .backgroundColor('#29364F')
          .borderRadius(10)
          .margin({ left: 7 })
          .onClick(() => this.openEditor(task))

        Button(task.status === '已完成' ? '撤销完成' : '完成')
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor('#286A5B')
          .borderRadius(10)
          .margin({ left: 7 })
          .onClick(() => this.toggleTask(task))

        Blank()

        Button('删除')
          .fontSize(10)
          .fontColor('#FFD0D0')
          .backgroundColor('#4B2935')
          .borderRadius(10)
          .onClick(() => this.removeTask(task.id))
      }
      .width('100%')
      .margin({ top: 14 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#172238')
    .borderRadius(17)
  }

  @Builder
  editorPanel() {
    Column() {
      Row() {
        Text(this.editingId.length > 0 ? '编辑任务' : '创建任务')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#F3F5FB')

        Blank()

        Text('关闭')
          .fontSize(11)
          .fontColor('#A99FFF')
          .onClick(() => this.showEditor = false)
      }
      .width('100%')

      TextInput({ text: this.titleInput, placeholder: '任务名称（必填）' })
        .fontSize(13)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 13 })
        .onChange((value: string) => this.titleInput = value)

      TextInput({ text: this.subjectInput, placeholder: '所属科目，例如：机器学习' })
        .fontSize(12)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 9 })
        .onChange((value: string) => this.subjectInput = value)

      TextInput({ text: this.dueAtInput, placeholder: '截止时间，例如：今天 20:00' })
        .fontSize(12)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 9 })
        .onChange((value: string) => this.dueAtInput = value)

      TextArea({ text: this.descriptionInput, placeholder: '任务说明' })
        .height(82)
        .fontSize(12)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 9 })
        .onChange((value: string) => this.descriptionInput = value)

      Text('优先级')
        .fontSize(11)
        .fontColor('#AAB6CF')
        .margin({ top: 12 })

      Row() {
        Button('普通')
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor(this.priorityInput === '普通' ? '#786BFF' : '#29364F')
          .onClick(() => this.priorityInput = '普通')

        Button('中优先级')
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor(this.priorityInput === '中优先级' ? '#786BFF' : '#29364F')
          .margin({ left: 8 })
          .onClick(() => this.priorityInput = '中优先级')

        Button('高优先级')
          .fontSize(10)
          .fontColor('#FFFFFF')
          .backgroundColor(this.priorityInput === '高优先级' ? '#786BFF' : '#29364F')
          .margin({ left: 8 })
          .onClick(() => this.priorityInput = '高优先级')
      }
      .width('100%')
      .margin({ top: 8 })

      Row() {
        Button('保存任务')
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#786BFF')
          .layoutWeight(1)
          .onClick(() => this.saveTask())

        Button('取消')
          .fontSize(12)
          .fontColor('#DCE3F2')
          .backgroundColor('#29364F')
          .layoutWeight(1)
          .margin({ left: 9 })
          .onClick(() => this.showEditor = false)
      }
      .width('100%')
      .margin({ top: 15 })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#202448')
    .borderRadius(18)
    .margin({ bottom: 15 })
  }

  build() {
    Scroll() {
      Column() {
        Column() {
          Text('PLAN YOUR DAY')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#91A0BD')

          Text('学习计划')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F5F7FC')
            .margin({ top: 6 })

          Text('创建、编辑和管理你的学习任务。')
            .fontSize(12)
            .fontColor('#AAB6CF')
            .margin({ top: 8 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Row() {
          Column() {
            Text(this.tasks.length.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFFFFF')
            Text('全部任务')
              .fontSize(10)
              .fontColor('#AAB6CF')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Column() {
            Text(this.tasks.filter((task: StudyTask) => task.status !== '已完成').length.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#55D8B4')
            Text('待完成')
              .fontSize(10)
              .fontColor('#AAB6CF')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          Column() {
            Text(this.tasks.filter((task: StudyTask) => task.status === '已完成').length.toString())
              .fontSize(24)
              .fontWeight(FontWeight.Bold)
              .fontColor('#A99FFF')
            Text('已完成')
              .fontSize(10)
              .fontColor('#AAB6CF')
              .margin({ top: 4 })
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)
        }
        .width('100%')
        .padding(17)
        .backgroundColor('#172238')
        .borderRadius(18)
        .margin({ top: 20 })

        Row() {
          Text('任务列表')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F3F5FB')

          Blank()

          Button(this.showEditor ? '收起表单' : '＋ 新建任务')
            .fontSize(10)
            .fontColor('#FFFFFF')
            .backgroundColor('#786BFF')
            .borderRadius(11)
            .onClick(() => {
              if (this.showEditor) {
                this.showEditor = false;
              } else {
                this.openEditor();
              }
            })
        }
        .width('100%')
        .margin({ top: 23, bottom: 12 })

        if (this.showEditor) {
          this.editorPanel()
        }

        TextInput({ placeholder: '搜索任务名称或科目' })
          .fontSize(11)
          .fontColor('#FFFFFF')
          .backgroundColor('#172238')
          .borderRadius(13)
          .onChange((value: string) => this.searchText = value)

        Row() {
          this.filterChip('全部')
          this.filterChip('待完成')
          this.filterChip('已完成')
        }
        .width('100%')
        .margin({ top: 11, bottom: 13 })

        if (this.errorText.length > 0) {
          Text(this.errorText)
            .fontSize(11)
            .fontColor('#FF9C9C')
            .width('100%')
            .margin({ bottom: 10 })
        }

        if (this.isLoading) {
          Text('正在读取任务...')
            .fontSize(12)
            .fontColor('#AAB6CF')
            .margin({ top: 20 })
        } else if (this.getFilteredTasks().length === 0) {
          Column() {
            Text('暂无匹配任务')
              .fontSize(14)
              .fontColor('#E7EAF3')
            Text('点击「新建任务」创建你的第一个学习目标。')
              .fontSize(10)
              .fontColor('#91A0BD')
              .margin({ top: 7 })
          }
          .width('100%')
          .padding(24)
          .backgroundColor('#172238')
          .borderRadius(17)
        } else {
          ForEach(this.getFilteredTasks(), (task: StudyTask) => {
            this.taskCard(task)
          }, (task: StudyTask) => task.id)
        }

        Text('任务数据保存在本地 RDB 数据库中，关闭并重新打开应用后仍会保留。')
          .fontSize(10)
          .fontColor('#8291AD')
          .margin({ top: 18, bottom: 16 })
      }
      .width('100%')
      .padding({ left: 21, right: 21, top: 24, bottom: 25 })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#0B1020')
  }
}
