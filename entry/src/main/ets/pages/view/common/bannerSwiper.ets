import router from '@ohos.router';

interface BannerItem {
  id: string;
  title: string;
  subtitle: string;
  imageUrl: string;
  linkType: string;
  linkValue: string;
}

@Component
export struct BannerSwiper {
  @State currentIndex: number = 0
  private bannerList: BannerItem[] = [
    { id: '1', title: '考研倒计时', subtitle: '距离考试还有XX天', imageUrl: '', linkType: 'page', linkValue: 'pages/view/examTimer/index' },
    { id: '2', title: '每日单词', subtitle: '打卡学习新单词', imageUrl: '', linkType: 'page', linkValue: 'pages/view/study/word' },
    { id: '3', title: '学习计划', subtitle: '制定你的考研目标', imageUrl: '', linkType: 'page', linkValue: 'pages/view/study/plan' },
    { id: '4', title: '视频课程', subtitle: '观看考研视频教程', imageUrl: '', linkType: 'page', linkValue: 'pages/view/study/video' }
  ]

  getGradientColors(index: number): Array<string> {
    let gradients: Array<Array<string>> = [
      ['#FF6B6B', '#FF8E53'],
      ['#667eea', '#764ba2'],
      ['#11998e', '#38ef7d'],
      ['#fc4a1a', '#f7b733']
    ];
    return gradients[index % gradients.length];
  }

  getIconForBanner(index: number): Resource {
    let icons: Resource[] = [
      $r('app.media.timer'),
      $r('app.media.word_icon'),
      $r('app.media.plan_icon'),
      $r('app.media.video_icon')
    ];
    return icons[index % icons.length];
  }

  handleBannerClick(banner: BannerItem): void {
    if (banner.linkType === 'page') {
      router.pushUrl({ url: banner.linkValue });
    }
  }

  build() {
    Column({ space: 10 }) {
      Swiper() {
        ForEach(this.bannerList, (banner: BannerItem, index: number) => {
          Column() {
            // 渐变背景
            Column()
              .width('100%')
              .height('100%')
              .linearGradient({
                direction: GradientDirection.ToBottomEnd,
                colors: [[this.getGradientColors(index)[0], 0.0], [this.getGradientColors(index)[1], 1.0]]
              })

            // 内容
            Column({ space: 10 }) {
              Row() {
                Image(this.getIconForBanner(index))
                  .width(50)
                  .height(50)
                  .fillColor('#FFFFFF')

                Column({ space: 5 }) {
                  Text(banner.title)
                    .fontSize(20)
                    .fontWeight(FontWeight.Bold)
                    .fontColor('#FFFFFF')

                  Text(banner.subtitle)
                    .fontSize(14)
                    .fontColor('rgba(255, 255, 255, 0.8)')
                }
                .alignItems(HorizontalAlign.Start)
                .margin({ left: 15 })
              }
              .width('100%')
            }
            .width('85%')
            .position({ y: '25%' })

            // 装饰元素
            Column()
              .width(100)
              .height(100)
              .borderRadius(50)
              .backgroundColor('rgba(255, 255, 255, 0.1)')
              .position({ x: '80%', y: '60%' })

            Column()
              .width(60)
              .height(60)
              .borderRadius(30)
              .backgroundColor('rgba(255, 255, 255, 0.1)')
              .position({ x: '5%', y: '70%' })
          }
          .width('100%')
          .height('100%')
          .borderRadius(16)
          .overflow('hidden')
          .onClick(() => {
            this.handleBannerClick(banner);
          })
        })
      }
      .width('100%')
      .height(150)
      .autoPlay(true)
      .interval(4000)
      .indicator(
        new DotIndicator()
          .selectedColor('#FFFFFF')
          .color('rgba(255, 255, 255, 0.4)')
          .itemWidth(8)
          .itemHeight(8)
          .selectedItemWidth(20)
          .selectedItemHeight(8)
      )
      .onChange((index: number) => {
        this.currentIndex = index;
      })
      .curve(Curve.Ease)
    }
    .width('100%')
    .padding({ left: 15, right: 15 })
  }
}
