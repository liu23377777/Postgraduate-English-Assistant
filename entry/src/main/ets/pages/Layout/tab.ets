import { bookIndex } from '../view/book/index'
import { settingIndex } from '../view/setting/index'
import { addIndex } from '../view/add/index'
import { examTimerIndex } from '../view/examTimer/tabIndex'
import { studyMainIndex } from '../view/study/mainIndex'
import { bookItem } from '../../utils/dataInterface'

import { getLastMonthDates } from '../../utils/time'
import { JSON } from '@kit.ArkTS'
import { readFile } from '../../utils/file'

@Component
export struct TabsPage {
  @State currentIndex: number = 0
  @Provide @Watch('onPushDataChange') todayData: bookItem[] = []
  @Provide allData: bookItem[] = []
  @Provide lastMonth: string[] = getLastMonthDates();
  @Provide dailyCount: number = 0
  @Provide allIncome: number = 0
  @Provide allOutcome: number = 0
  private tabsController: TabsController = new TabsController()

  onPushDataChange(): void {
    if (this.todayData.length) {
      let last: bookItem = this.todayData[this.todayData.length - 1];
      this.dailyCount += 1;
      let sum: number = parseFloat(last.sum);
      if (last.type === '收入') {
        this.allIncome += sum;
      } else {
        this.allOutcome -= sum;
      }
      this.allData.unshift(last);
    }
  }

  aboutToAppear(): void {
    for (let i: number = 0; i < this.lastMonth.length; i++) {
      let date: string = this.lastMonth[i];
      readFile(date).then((res: bookItem[]) => {
        this.allData = [...res, ...this.allData];
        for (let j: number = 0; j < res.length; j++) {
          let item: bookItem = res[j];
          this.dailyCount += 1;
          let sum: number = parseFloat(item.sum);
          if (item.type === '支出') {
            this.allOutcome -= sum;
          } else {
            this.allIncome += sum;
          }
        }
      });
    }
  }

  @Builder
  TabBuilder(title: string, targetIndex: number, normalImg: Resource, selectedImg: Resource) {
    Column() {
      Image(this.currentIndex === targetIndex ? selectedImg : normalImg)
        .width(28)
        .height(28)
      if (this.currentIndex === targetIndex) {
        Text(title)
          .fontSize(14)
          .margin({ top: 4 })
          .fontColor(this.currentIndex === targetIndex ? $r("app.color.Selected_icon") : $r("app.color.icon_color"))
      }
    }
    .backgroundColor($r('sys.color.white'))
    .width('100%')
    .height(60)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentIndex = targetIndex;
      this.tabsController.changeIndex(this.currentIndex);
    })
  }

  build() {
    Column() {
      Tabs({ barPosition: BarPosition.End, controller: this.tabsController, index: 0 }) {
        TabContent() {
          studyMainIndex()
        }.tabBar(this.TabBuilder('首页', 0, $r('app.media.home'), $r('app.media.home_select')))

        TabContent() {
          examTimerIndex()
        }.tabBar(this.TabBuilder('计时', 1, $r('app.media.timer'), $r('app.media.timer_select')))

        TabContent() {
          addIndex()
        }.tabBar(this.TabBuilder('新增', 2, $r('app.media.add'), $r('app.media.add_select')))

        TabContent() {
          settingIndex()
        }.tabBar(this.TabBuilder('设置', 3, $r('app.media.setting'), $r('app.media.setting_select')))
      }
      .scrollable(false)
      .animationDuration(1)
    }
    .backgroundColor($r("app.color.tabBar"))
    .width('100%')
    .height('100%')
  }
}
