import { BusinessError } from '@kit.BasicServicesKit';
import { StudyNote } from '../models/StudyNote';
import { RoutePayload } from '../models/RoutePayload';
import { NoteViewModel } from '../viewmodels/NoteViewModel';

@Component
export struct NotesPage {
  @Consume('navPathStack')
  navPathStack: NavPathStack;

  @State notes: StudyNote[] = [];
  @State isLoading: boolean = false;
  @State showEditor: boolean = false;
  @State errorText: string = '';
  @State searchText: string = '';

  @State editingId: string = '';
  @State titleInput: string = '';
  @State contentInput: string = '';
  @State categoryInput: string = '未分类';
  @State tagsInput: string = '';
  @State editingCreatedAt: number = 0;

  private viewModel: NoteViewModel = new NoteViewModel();

  aboutToAppear(): void {
    this.loadNotes();
  }

  private loadNotes(): void {
    this.isLoading = true;
    this.viewModel.getNotes()
      .then((items: StudyNote[]) => {
        this.notes = items;
        this.errorText = '';
        this.isLoading = false;
      })
      .catch((error: BusinessError) => {
        this.errorText = '笔记读取失败：' + error.message;
        this.isLoading = false;
      });
  }

  private getFilteredNotes(): StudyNote[] {
    const keyword = this.searchText.trim().toLowerCase();
    return this.notes.filter((note: StudyNote) => {
      return keyword.length === 0 ||
        note.title.toLowerCase().includes(keyword) ||
        note.content.toLowerCase().includes(keyword) ||
        note.category.toLowerCase().includes(keyword) ||
        note.tags.toLowerCase().includes(keyword);
    });
  }

  private openEditor(note?: StudyNote): void {
    this.errorText = '';
    if (note !== undefined) {
      this.editingId = note.id;
      this.titleInput = note.title;
      this.contentInput = note.content;
      this.categoryInput = note.category;
      this.tagsInput = note.tags;
      this.editingCreatedAt = note.createdAt;
    } else {
      this.editingId = '';
      this.titleInput = '';
      this.contentInput = '';
      this.categoryInput = '未分类';
      this.tagsInput = '';
      this.editingCreatedAt = Date.now();
    }
    this.showEditor = true;
  }

  private saveNote(): void {
    const title = this.titleInput.trim();
    if (title.length === 0) {
      this.errorText = '请先填写笔记标题。';
      return;
    }

    const now = Date.now();
    const id = this.editingId.length > 0 ? this.editingId : 'NOTE-' + now.toString();
    const note = new StudyNote(
      id,
      title,
      this.contentInput.trim(),
      this.categoryInput.trim().length > 0 ? this.categoryInput.trim() : '未分类',
      this.tagsInput.trim(),
      this.editingCreatedAt,
      now
    );

    const savePromise = this.editingId.length > 0
      ? this.viewModel.updateNote(note)
      : this.viewModel.createNote(note);

    savePromise
      .then(() => {
        this.showEditor = false;
        this.errorText = '';
        this.loadNotes();
      })
      .catch((error: BusinessError) => {
        this.errorText = '保存失败：' + error.message;
      });
  }

  private removeNote(id: string): void {
    this.viewModel.deleteNote(id)
      .then(() => this.loadNotes())
      .catch((error: BusinessError) => {
        this.errorText = '删除失败：' + error.message;
      });
  }

  private openDetail(note: StudyNote): void {
    this.navPathStack.pushPath({
      name: 'NoteDetail',
      param: new RoutePayload(
        note.id,
        note.title,
        note.category + ' · ' + note.tags,
        note.content
      )
    });
  }

  @Builder
  noteCard(note: StudyNote) {
    Column() {
      Row() {
        Text(note.category)
          .fontSize(9)
          .fontColor('#A99FFF')
          .backgroundColor('#302D54')
          .padding({ left: 9, right: 9, top: 6, bottom: 6 })
          .borderRadius(9)

        Blank()

        Text(note.tags.length > 0 ? note.tags : '无标签')
          .fontSize(9)
          .fontColor('#8291AD')
          .maxLines(1)
      }
      .width('100%')

      Text(note.title)
        .fontSize(15)
        .fontWeight(FontWeight.Bold)
        .fontColor('#F2F5FC')
        .margin({ top: 13 })

      Text(note.content.length > 0 ? note.content : '暂无正文内容')
        .fontSize(11)
        .fontColor('#AAB6CF')
        .maxLines(3)
        .margin({ top: 8 })

      Row() {
        Button('打开')
          .fontSize(10)
          .fontColor('#D9D5FF')
          .backgroundColor('#302D54')
          .borderRadius(10)
          .onClick(() => this.openDetail(note))

        Button('编辑')
          .fontSize(10)
          .fontColor('#DCE3F2')
          .backgroundColor('#29364F')
          .borderRadius(10)
          .margin({ left: 8 })
          .onClick(() => this.openEditor(note))

        Blank()

        Button('删除')
          .fontSize(10)
          .fontColor('#FFD0D0')
          .backgroundColor('#4B2935')
          .borderRadius(10)
          .onClick(() => this.removeNote(note.id))
      }
      .width('100%')
      .margin({ top: 13 })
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
        Text(this.editingId.length > 0 ? '编辑笔记' : '新建笔记')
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

      TextInput({ text: this.titleInput, placeholder: '笔记标题（必填）' })
        .fontSize(13)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 13 })
        .onChange((value: string) => this.titleInput = value)

      TextInput({ text: this.categoryInput, placeholder: '分类，例如：机器学习' })
        .fontSize(12)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 9 })
        .onChange((value: string) => this.categoryInput = value)

      TextArea({ text: this.contentInput, placeholder: '记录知识点、实验结论或学习心得...' })
        .height(145)
        .fontSize(12)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 9 })
        .onChange((value: string) => this.contentInput = value)

      TextInput({ text: this.tagsInput, placeholder: '标签，用逗号分隔' })
        .fontSize(12)
        .fontColor('#FFFFFF')
        .backgroundColor('#202B43')
        .borderRadius(12)
        .margin({ top: 9 })
        .onChange((value: string) => this.tagsInput = value)

      Row() {
        Button('保存笔记')
          .fontSize(12)
          .fontColor('#FFFFFF')
          .backgroundColor('#786BFF')
          .layoutWeight(1)
          .onClick(() => this.saveNote())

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
          Text('KNOWLEDGE SPACE')
            .fontSize(10)
            .fontWeight(FontWeight.Bold)
            .fontColor('#91A0BD')

          Text('知识笔记')
            .fontSize(26)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F5F7FC')
            .margin({ top: 6 })

          Text('记录灵感，让知识留下来。')
            .fontSize(12)
            .fontColor('#AAB6CF')
            .margin({ top: 8 })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        Row() {
          Text('笔记管理')
            .fontSize(17)
            .fontWeight(FontWeight.Bold)
            .fontColor('#F2F5FC')

          Blank()

          Button(this.showEditor ? '收起表单' : '＋ 新建笔记')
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
        .margin({ top: 22, bottom: 12 })

        if (this.showEditor) {
          this.editorPanel()
        }

        TextInput({ placeholder: '搜索标题、正文、分类或标签' })
          .fontSize(11)
          .fontColor('#FFFFFF')
          .backgroundColor('#172238')
          .borderRadius(14)
          .onChange((value: string) => this.searchText = value)

        Row() {
          Text(this.notes.length.toString() + ' 条笔记')
            .fontSize(10)
            .fontColor('#8291AD')

          Blank()

          Text('本地 RDB')
            .fontSize(10)
            .fontColor('#55D8B4')
        }
        .width('100%')
        .margin({ top: 17, bottom: 12 })

        if (this.errorText.length > 0) {
          Text(this.errorText)
            .fontSize(11)
            .fontColor('#FF9C9C')
            .width('100%')
            .margin({ bottom: 10 })
        }

        if (this.isLoading) {
          Text('正在读取笔记...')
            .fontSize(12)
            .fontColor('#AAB6CF')
            .margin({ top: 20 })
        } else if (this.getFilteredNotes().length === 0) {
          Column() {
            Text('暂无匹配笔记')
              .fontSize(14)
              .fontColor('#E7EAF3')
            Text('点击「新建笔记」记录你的第一个知识点。')
              .fontSize(10)
              .fontColor('#91A0BD')
              .margin({ top: 7 })
          }
          .width('100%')
          .padding(24)
          .backgroundColor('#172238')
          .borderRadius(17)
        } else {
          ForEach(this.getFilteredNotes(), (note: StudyNote) => {
            this.noteCard(note)
          }, (note: StudyNote) => note.id)
        }

        Text('笔记内容保存在本地数据库，应用重启后不会丢失。')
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
