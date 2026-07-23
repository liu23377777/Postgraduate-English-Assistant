import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { StudyPlan, getStudyPlans, addStudyPlan, addStudyRecord, deleteStudyPlan } from '../../../utils/studyPlanManager';

@Entry
@Component
struct StudyPlanPage {
  @State plans: StudyPlan[] = []
  @State isAdding: boolean = false
  @State newTitle: string = ''
  @State newDesc: string = ''
  @State newHours: string = ''
  @State newStartDate: string = ''
  @State newEndDate: string = ''

  async aboutToAppear(): Promise<void> {
    await this.loadPlans();
  }

  async loadPlans(): Promise<void> {
    this.plans = await getStudyPlans();
  }

  async handleAddPlan(): Promise<void> {
    if (!this.newTitle.trim()) {
      promptAction.showToast({ message: '请输入计划标题', bottom: 300 });
      return;
    }
    if (!this.newHours || parseFloat(this.newHours) <= 0) {
      promptAction.showToast({ message: '请输入有效的目标时长', bottom: 300 });
      return;
    }

    await addStudyPlan(
      this.newTitle.trim(),
      this.newDesc.trim(),
      parseFloat(this.newHours),
      this.newStartDate || new Date().toISOString().split('T')[0],
      this.newEndDate || new Date(Date.now() + 30 * 24 * 60 * 60 * 1000).toISOString().split('T')[0]
    );

    this.isAdding = false;
    this.newTitle = '';
    this.newDesc = '';
    this.newHours = '';
    this.newStartDate = '';
    this.newEndDate = '';

    await this.loadPlans();
    promptAction.showToast({ message: '计划创建成功', bottom: 300 });
  }

  getProgressPercent(plan: StudyPlan): number {
    if (plan.targetHours === 0) return 0;
    return Math.min(100, Math.round((plan.completedHours / plan.targetHours) * 100));
  }

  getAdvanceHours(plan: StudyPlan): number {
    let remainingHours: number = Math.max(0, plan.targetHours - plan.completedHours);
    return Math.min(plan.targetHours / 10, remainingHours);
  }

  formatHours(hours: number): string {
    if (Math.round(hours) === hours) {
      return hours.toString();
    }
    return hours.toFixed(1);
  }

  async handleAdvancePlan(plan: StudyPlan): Promise<void> {
    let advanceHours: number = this.getAdvanceHours(plan);
    if (advanceHours <= 0) {
      await deleteStudyPlan(plan.id);
      await this.loadPlans();
      promptAction.showToast({ message: '任务已完成并删除', bottom: 300 });
      return;
    }

    let willComplete: boolean = plan.completedHours + advanceHours >= plan.targetHours;
    let today: string = new Date().toISOString().split('T')[0];
    await addStudyRecord(plan.id, today, advanceHours, '手动推进学习进度');

    if (willComplete) {
      await deleteStudyPlan(plan.id);
      promptAction.showToast({ message: '任务已完成并删除', bottom: 300 });
    } else {
      let nextPercent: number = Math.min(100, Math.round(((plan.completedHours + advanceHours) / plan.targetHours) * 100));
      promptAction.showToast({ message: `已推进 ${nextPercent}%`, bottom: 300 });
    }
    await this.loadPlans();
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

        Text('学习计划')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text('添加')
          .fontSize(16)
          .fontColor('#FF6B6B')
          .onClick(() => {
            this.isAdding = true;
          })
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      if (this.isAdding) {
        this.buildAddForm()
      }

      Scroll() {
        Column({ space: 15 }) {
          if (this.plans.length === 0) {
            this.buildEmptyState()
          } else {
            ForEach(this.plans, (plan: StudyPlan) => {
              this.buildPlanCard(plan)
            })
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

  @Builder
  buildAddForm() {
    Column({ space: 15 }) {
      Text('创建新计划')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      TextInput({ placeholder: '计划标题', text: this.newTitle })
        .width('100%')
        .height(45)
        .onChange((value: string) => {
          this.newTitle = value;
        })

      TextInput({ placeholder: '计划描述（选填）', text: this.newDesc })
        .width('100%')
        .height(45)
        .onChange((value: string) => {
          this.newDesc = value;
        })

      TextInput({ placeholder: '目标学习时长（小时）', text: this.newHours })
        .width('100%')
        .height(45)
        .type(InputType.Number)
        .onChange((value: string) => {
          this.newHours = value;
        })

      Row({ space: 10 }) {
        Button('取消')
          .width('48%')
          .height(40)
          .fontSize(14)
          .backgroundColor('#F5F5F5')
          .fontColor('#666666')
          .onClick(() => {
            this.isAdding = false;
          })

        Button('创建')
          .width('48%')
          .height(40)
          .fontSize(14)
          .backgroundColor('#FF6B6B')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.handleAddPlan();
          })
      }
    }
    .width('100%')
    .padding(15)
    .backgroundColor('#FFFFFF')
    .margin({ bottom: 10 })
  }

  @Builder
  buildEmptyState() {
    Column({ space: 15 }) {
      Image($r('app.media.plan_icon'))
        .width(80)
        .height(80)
        .fillColor('#CCCCCC')

      Text('暂无学习计划')
        .fontSize(16)
        .fontColor('#999999')

      Text('点击右上角"添加"创建新计划')
        .fontSize(14)
        .fontColor('#CCCCCC')
    }
    .width('100%')
    .padding(40)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildPlanCard(plan: StudyPlan) {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 5 }) {
          Text(plan.title)
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          if (plan.description) {
            Text(plan.description)
              .fontSize(12)
              .fontColor('#999999')
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text(plan.status === 'completed' ? '已完成' : (plan.status === 'in_progress' ? '进行中' : '待开始'))
          .fontSize(12)
          .fontColor(plan.status === 'completed' ? '#52C41A' : (plan.status === 'in_progress' ? '#FF6B6B' : '#999999'))
          .padding({ left: 10, right: 10, top: 4, bottom: 4 })
          .backgroundColor(plan.status === 'completed' ? 'rgba(82, 196, 26, 0.1)' : (plan.status === 'in_progress' ? 'rgba(255, 107, 107, 0.1)' : '#F5F5F5'))
          .borderRadius(10)
      }

      // 进度条
      Column({ space: 5 }) {
        Row() {
          Text(`${this.formatHours(plan.completedHours)} / ${this.formatHours(plan.targetHours)} 小时`)
            .fontSize(12)
            .fontColor('#666666')

          Blank()

          Text(`${this.getProgressPercent(plan)}%`)
            .fontSize(12)
            .fontColor('#FF6B6B')
            .fontWeight(FontWeight.Bold)
        }

        Row() {
          Row()
            .width(`${this.getProgressPercent(plan)}%`)
            .height(6)
            .backgroundColor('#FF6B6B')
            .borderRadius(3)

          Row()
            .layoutWeight(1)
            .height(6)
            .backgroundColor('#F0F0F0')
            .borderRadius(3)
        }
      }

      Row() {
        Text(`${plan.startDate} 至 ${plan.endDate}`)
          .fontSize(11)
          .fontColor('#CCCCCC')

        Blank()

        Text('推进')
          .fontSize(12)
          .fontColor('#52C41A')
          .margin({ right: 15 })
          .onClick(() => {
            this.handleAdvancePlan(plan);
          })

        Text('删除')
          .fontSize(12)
          .fontColor('#FF6B6B')
          .onClick(() => {
            AlertDialog.show({
              title: '确认删除',
              message: '确定要删除这个学习计划吗？',
              buttons: [
                { value: '取消', action: () => {} },
                { value: '删除', action: async () => {
                  await deleteStudyPlan(plan.id);
                  await this.loadPlans();
                }}
              ]
            });
          })
      }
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
}
