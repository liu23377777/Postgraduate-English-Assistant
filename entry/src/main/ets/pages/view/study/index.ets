import router from '@ohos.router';

@Entry
@Component
struct StudyMainPage {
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

        Text('考研学习')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Blank()
          .width(24)
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      Scroll() {
        Column({ space: 15 }) {
          // 学习计划卡片
          this.buildFunctionCard('学习计划', '制定并跟踪学习目标', 'plan_icon', () => {
            router.pushUrl({ url: 'pages/view/study/plan' });
          })

          // 单词背诵卡片
          this.buildFunctionCard('单词背诵', '考研核心词汇复习', 'word_icon', () => {
            router.pushUrl({ url: 'pages/view/study/word' });
          })

          // 考研倒计时卡片
          this.buildFunctionCard('考研倒计时', '查看考试剩余时间', 'timer.svg', () => {
            router.pushUrl({ url: 'pages/view/examTimer/index' });
          })

          // 视频学习卡片
          this.buildFunctionCard('视频学习', '观看考研视频课程', 'video_icon', () => {
            router.pushUrl({ url: 'pages/view/study/video' });
          })

          // 音频学习卡片
          this.buildFunctionCard('音频学习', '收听考研英语听力', 'audio_icon', () => {
            router.pushUrl({ url: 'pages/view/study/audio' });
          })

          // 每日阅读卡片
          this.buildFunctionCard('每日阅读', '英语文章阅读练习', 'reading_icon', () => {
            router.pushUrl({ url: 'pages/view/study/reading' });
          })

          // 图片中心卡片
          this.buildFunctionCard('图片中心', '查看学习资料图片', 'image_icon', () => {
            router.pushUrl({ url: 'pages/view/study/gallery' });
          })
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
  buildFunctionCard(title: string, desc: string, icon: string, onClick: () => void) {
    Row() {
      Column() {
        Image($r(`app.media.${icon}`))
          .width(40)
          .height(40)
          .fillColor('#FF6B6B')
      }
      .width(60)
      .height(60)
      .backgroundColor('rgba(255, 107, 107, 0.1)')
      .borderRadius(15)
      .justifyContent(FlexAlign.Center)

      Column({ space: 5 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text(desc)
          .fontSize(12)
          .fontColor('#999999')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 15 })

      Image($r('app.media.right_arrow'))
        .width(16)
        .height(16)
        .fillColor('#CCCCCC')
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
    .onClick(onClick)
  }
}
