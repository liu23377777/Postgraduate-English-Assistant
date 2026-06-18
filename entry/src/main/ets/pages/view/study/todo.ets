import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';

interface TodoItem {
  key: string;
  name: string;
  isCompleted: boolean;
}

@Entry
@Component
struct StudyTodoPage {
  @State todoData: TodoItem[] = [
    { key: '1', name: '背诵考研核心词汇50个', isCompleted: false },
    { key: '2', name: '完成阅读理解练习2篇', isCompleted: false },
    { key: '3', name: '听力训练30分钟', isCompleted: false },
    { key: '4', name: '作文模板背诵', isCompleted: false }
  ]
  @State completedData: TodoItem[] = []
  @State newTaskName: string = ''

  generateKey(): string {
    return Date.now().toString() + Math.floor(Math.random() * 1000).toString();
  }

  addTodoItem(): void {
    if (this.newTaskName.trim() === '') {
      promptAction.showToast({ message: '请输入任务内容', bottom: 300 });
      return;
    }

    let newItem: TodoItem = {
      key: this.generateKey(),
      name: this.newTaskName.trim(),
      isCompleted: false
    };
    this.todoData.unshift(newItem);
    this.newTaskName = '';
    promptAction.showToast({ message: '任务已添加', bottom: 300 });
  }

  toggleComplete(item: TodoItem): void {
    item.isCompleted = !item.isCompleted;

    if (item.isCompleted) {
      // 从待办移到已完成
      let index: number = this.todoData.findIndex((t: TodoItem) => t.key === item.key);
      if (index !== -1) {
        this.todoData.splice(index, 1);
        this.completedData.unshift(item);
      }
      promptAction.showToast({ message: '太棒了，任务完成！', bottom: 300 });
    } else {
      // 从已完成移回待办
      let index: number = this.completedData.findIndex((t: TodoItem) => t.key === item.key);
      if (index !== -1) {
        this.completedData.splice(index, 1);
        this.todoData.unshift(item);
      }
    }
  }

  deleteTodoItem(item: TodoItem): void {
    if (item.isCompleted) {
      this.completedData = this.completedData.filter((t: TodoItem) => t.key !== item.key);
    } else {
      this.todoData = this.todoData.filter((t: TodoItem) => t.key !== item.key);
    }
    promptAction.showToast({ message: '任务已删除', bottom: 300 });
  }

  @Builder
  buildTodoItem(item: TodoItem, isCompleted: boolean) {
    Row() {
      // 完成按钮
      Column() {
        if (item.isCompleted) {
          Image($r('app.media.check_circle'))
            .width(24)
            .height(24)
            .fillColor('#52C41A')
        } else {
          Column()
            .width(22)
            .height(22)
            .borderWidth(2)
            .borderColor('#DDDDDD')
            .borderRadius(11)
        }
      }
      .width(30)
      .justifyContent(FlexAlign.Center)

      // 任务名称
      Text(item.name)
        .fontSize(15)
        .fontColor(item.isCompleted ? '#CCCCCC' : '#333333')
        .decoration({
          type: item.isCompleted ? TextDecorationType.LineThrough : TextDecorationType.None
        })
        .layoutWeight(1)
        .margin({ left: 12 })

      // 删除按钮
      Text('删除')
        .fontSize(13)
        .fontColor('#FF6B6B')
        .onClick(() => {
          this.deleteTodoItem(item);
        })
    }
    .width('100%')
    .padding({ left: 15, right: 15, top: 14, bottom: 14 })
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .margin({ bottom: 10 })
    .onClick(() => {
      this.toggleComplete(item);
    })
  }

  build() {
    Column() {
      // 顶部导航栏
      Row() {
        Image($r('app.media.back_arrow'))
          .width(24)
          .height(24)
          .fillColor('#333333')
          .onClick(() => {
            router.back();
          })

        Text('学习待办')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('完成 ' + this.completedData.length + '/' + (this.todoData.length + this.completedData.length))
          .fontSize(14)
          .fontColor('#FF6B6B')
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      // 添加任务输入框
      Row({ space: 10 }) {
        TextInput({ placeholder: '添加新的学习任务...', text: this.newTaskName })
          .width('100%')
          .height(45)
          .fontSize(14)
          .backgroundColor('#F5F5F5')
          .borderRadius(22)
          .padding({ left: 18 })
          .onChange((value: string) => {
            this.newTaskName = value;
          })
          .onSubmit(() => {
            this.addTodoItem();
          })

        Button('添加')
          .height(40)
          .fontSize(14)
          .backgroundColor('#FF6B6B')
          .borderRadius(20)
          .padding({ left: 15, right: 15 })
          .onClick(() => {
            this.addTodoItem();
          })
      }
      .width('100%')
      .padding({ left: 15, right: 15, top: 15, bottom: 15 })
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column({ space: 15 }) {
          // 待办任务
          if (this.todoData.length > 0) {
            Column({ space: 0 }) {
              Text('待完成')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .width('100%')
                .margin({ left: 15, bottom: 10 })

              ForEach(this.todoData, (item: TodoItem) => {
                this.buildTodoItem(item, false)
              })
            }
          }

          // 已完成任务
          if (this.completedData.length > 0) {
            Column({ space: 0 }) {
              Text('已完成')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#52C41A')
                .width('100%')
                .margin({ left: 15, bottom: 10 })

              ForEach(this.completedData, (item: TodoItem) => {
                this.buildTodoItem(item, true)
              })
            }
          }

          // 空状态
          if (this.todoData.length === 0 && this.completedData.length === 0) {
            Column({ space: 15 }) {
              Image($r('app.media.todo_icon'))
                .width(80)
                .height(80)
                .fillColor('#CCCCCC')

              Text('暂无学习任务')
                .fontSize(16)
                .fontColor('#999999')

              Text('添加任务开始学习吧')
                .fontSize(14)
                .fontColor('#CCCCCC')
            }
            .width('100%')
            .padding(40)
            .backgroundColor('#FFFFFF')
            .borderRadius(16)
          }
        }
        .padding(15)
      }
      .width('100%')
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
