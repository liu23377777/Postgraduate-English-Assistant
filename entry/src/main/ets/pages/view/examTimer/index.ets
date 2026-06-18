import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { ExamType, ExamInfo, saveExamInfo, getExamInfo, calculateRemainingDays, getExamName, getDefaultExamDate } from '../../../utils/examTimerManager';

@Entry
@Component
struct ExamTimerPage {
  @State examInfo: ExamInfo | null = null
  @State selectedExamType: ExamType = ExamType.GRADUATE
  @State targetDate: string = ''
  @State isEditing: boolean = false
  @State remainingDays: number = 0

  async aboutToAppear(): Promise<void> {
    await this.loadExamInfo();
  }

  async loadExamInfo(): Promise<void> {
    let info: ExamInfo | null = await getExamInfo();
    if (info !== null) {
      this.examInfo = info;
      this.selectedExamType = info.examType;
      this.targetDate = info.targetDate;
      this.remainingDays = calculateRemainingDays(info.targetDate);
    } else {
      this.selectedExamType = ExamType.GRADUATE;
      this.targetDate = getDefaultExamDate(ExamType.GRADUATE);
      this.remainingDays = calculateRemainingDays(this.targetDate);
    }
  }

  async handleSave(): Promise<void> {
    if (!this.targetDate) {
      promptAction.showToast({ message: '请选择考试日期', bottom: 300 });
      return;
    }

    let newExamInfo: ExamInfo = {
      examType: this.selectedExamType,
      examName: getExamName(this.selectedExamType),
      targetDate: this.targetDate,
      totalDays: this.remainingDays,
      remainingDays: calculateRemainingDays(this.targetDate),
      lastUpdate: new Date().toISOString()
    };

    await saveExamInfo(newExamInfo);
    this.examInfo = newExamInfo;
    this.isEditing = false;
    promptAction.showToast({ message: '保存成功', bottom: 300 });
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

        Text('考研英语四六级计时')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        if (!this.isEditing) {
          Text('编辑')
            .fontSize(16)
            .fontColor('#FF6B6B')
            .onClick(() => {
              this.isEditing = true;
            })
        } else {
          Text('取消')
            .fontSize(16)
            .fontColor('#999999')
            .onClick(() => {
              this.isEditing = false;
              this.loadExamInfo();
            })
        }
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column({ space: 20 }) {
          // 倒计时卡片
          this.buildCountdownCard()

          // 考试设置卡片
          if (this.isEditing) {
            this.buildEditCard()
          }

          // 每日一句卡片
          this.buildDailySentenceCard()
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

  @Builder
  buildCountdownCard() {
    Column() {
      // 考试类型标签
      Row() {
        Text(this.examInfo !== null ? this.examInfo.examName : '考研英语')
          .fontSize(14)
          .fontColor('#FF6B6B')
          .padding({ left: 12, right: 12, top: 4, bottom: 4 })
          .backgroundColor('rgba(255, 107, 107, 0.1)')
          .borderRadius(12)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({ top: 20 })

      // 倒计时天数
      Text(this.remainingDays.toString())
        .fontSize(80)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FF6B6B')
        .margin({ top: 10 })

      Text('天')
        .fontSize(18)
        .fontColor('#666666')
        .margin({ bottom: 20 })

      // 目标日期
      Row() {
        Text('距离考试还有')
          .fontSize(14)
          .fontColor('#999999')

        Text(this.targetDate)
          .fontSize(14)
          .fontColor('#FF6B6B')
          .fontWeight(FontWeight.Medium)
      }
      .margin({ bottom: 20 })
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  buildEditCard() {
    Column({ space: 15 }) {
      Text('设置考试信息')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')
        .margin({ top: 10 })

      // 考试类型选择
      Column({ space: 10 }) {
        Text('考试类型')
          .fontSize(14)
          .fontColor('#666666')
          .width('100%')

        Row({ space: 10 }) {
          this.buildExamTypeButton('考研英语', ExamType.GRADUATE)
          this.buildExamTypeButton('四级', ExamType.CET4)
          this.buildExamTypeButton('六级', ExamType.CET6)
        }
        .width('100%')
      }

      // 日期选择
      Column({ space: 10 }) {
        Text('考试日期')
          .fontSize(14)
          .fontColor('#666666')
          .width('100%')

        Row() {
          Text(this.targetDate || '请选择日期')
            .fontSize(16)
            .fontColor(this.targetDate ? '#333333' : '#999999')

          Blank()

          Text('选择日期')
            .fontSize(14)
            .fontColor('#FF6B6B')
            .onClick(() => {
              DatePickerDialog.show({
                start: new Date(),
                end: new Date(new Date().setFullYear(new Date().getFullYear() + 2)),
                selected: new Date(this.targetDate || Date.now()),
                onAccept: (date: DatePickerResult) => {
                  let year: number = date.year ?? new Date().getFullYear();
                  let month: number = (date.month ?? 0) + 1;
                  let day: number = date.day ?? 1;
                  let selectedDate: string = year + '-' + month.toString().padStart(2, '0') + '-' + day.toString().padStart(2, '0');
                  this.targetDate = selectedDate;
                  this.remainingDays = calculateRemainingDays(this.targetDate);
                }
              })
            })
        }
        .width('100%')
        .padding(15)
        .backgroundColor('#F5F5F5')
        .borderRadius(10)
      }

      // 保存按钮
      Button('保存设置')
        .width('100%')
        .height(45)
        .fontSize(16)
        .fontColor('#FFFFFF')
        .backgroundColor('#FF6B6B')
        .borderRadius(22)
        .onClick(() => {
          this.handleSave();
        })
        .margin({ top: 10, bottom: 10 })
    }
    .width('100%')
    .padding(15)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  buildExamTypeButton(name: string, type: ExamType) {
    Column() {
      Text(name)
        .fontSize(14)
        .fontColor(this.selectedExamType === type ? '#FFFFFF' : '#666666')
    }
    .padding({ left: 20, right: 20, top: 10, bottom: 10 })
    .backgroundColor(this.selectedExamType === type ? '#FF6B6B' : '#F5F5F5')
    .borderRadius(20)
    .onClick(() => {
      this.selectedExamType = type;
      this.targetDate = getDefaultExamDate(type);
      this.remainingDays = calculateRemainingDays(this.targetDate);
    })
  }

  @Builder
  buildDailySentenceCard() {
    Column({ space: 15 }) {
      Row() {
        Image($r('app.media.book_icon'))
          .width(20)
          .height(20)
          .fillColor('#FF6B6B')

        Text('每日一句')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ left: 8 })
      }
      .width('100%')

      Text('"Success is not final, failure is not fatal: it is the courage to continue that counts."')
        .fontSize(14)
        .fontColor('#666666')
        .fontStyle(FontStyle.Italic)
        .width('100%')

      Text('— Winston Churchill')
        .fontSize(12)
        .fontColor('#999999')
        .width('100%')
        .textAlign(TextAlign.End)
        .margin({ top: 5 })
    }
    .width('100%')
    .padding(15)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetX: 0,
      offsetY: 2
    })
    .margin({ bottom: 20 })
  }
}
