import router from '@ohos.router';

interface BannerItem {
  id: string;
  title: string;
  subtitle: string;
  gradient: Array<string>;
}

@Component
export struct studyMainIndex {
  @State currentBannerIndex: number = 0

  private bannerList: BannerItem[] = [
    { id: '1', title: '考研倒计时', subtitle: '距离考试还有XX天', gradient: ['#FF6B6B', '#FF8E53'] },
    { id: '2', title: '每日单词', subtitle: '打卡学习新单词', gradient: ['#667eea', '#764ba2'] },
    { id: '3', title: '学习计划', subtitle: '制定你的考研目标', gradient: ['#11998e', '#38ef7d'] },
    { id: '4', title: '视频课程', subtitle: '观看考研视频教程', gradient: ['#fc4a1a', '#f7b733'] }
  ]

  @Builder
  buildBannerItem(banner: BannerItem, index: number) {
    Column() {
      Row({ space: 15 }) {
        Column({ space: 8 }) {
          Text(banner.title)
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')

          Text(banner.subtitle)
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.8)')
        }
        .alignItems(HorizontalAlign.Start)

        Blank()
      }
      .width('100%')
      .padding({ left: 20, right: 20 })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [[banner.gradient[0], 0.0], [banner.gradient[1], 1.0]]
    })
  }

  @Builder
  buildGridItem(icon: string, title: string, bgColor: string, onClick: () => void) {
    Column() {
      Column() {
        Image($r(`app.media.${icon}`))
          .width(36)
          .height(36)
          .fillColor('#FFFFFF')
      }
      .width(60)
      .height(60)
      .backgroundColor(bgColor)
      .borderRadius(16)
      .justifyContent(FlexAlign.Center)
      .shadow({
        radius: 8,
        color: 'rgba(0, 0, 0, 0.15)',
        offsetX: 0,
        offsetY: 4
      })

      Text(title)
        .fontSize(13)
        .fontColor('#333333')
        .margin({ top: 8 })
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .onClick(onClick)
  }

  build() {
    Scroll() {
      Column({ space: 15 }) {
        // 轮播图
        Column() {
          Swiper() {
            ForEach(this.bannerList, (banner: BannerItem, index: number) => {
              this.buildBannerItem(banner, index)
            })
          }
          .width('100%')
          .height(150)
          .autoPlay(true)
          .interval(3000)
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
            this.currentBannerIndex = index;
          })
          .curve(Curve.Ease)
          .onClick(() => {
            // 根据当前轮播图跳转
            let targetPage: string = '';
            switch (this.currentBannerIndex) {
              case 0:
                targetPage = 'pages/view/examTimer/index';
                break;
              case 1:
                targetPage = 'pages/view/study/word';
                break;
              case 2:
                targetPage = 'pages/view/study/plan';
                break;
              case 3:
                targetPage = 'pages/view/study/video';
                break;
              default:
                targetPage = 'pages/view/examTimer/index';
            }
            router.pushUrl({ url: targetPage });
          })
        }
        .width('100%')
        .padding({ left: 15, right: 15 })
        .margin({ top: 10 })

        // 功能网格区域
        Column({ space: 10 }) {
          // 第一行标题
          Text('学习功能')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('100%')
            .margin({ left: 15, bottom: 5 })

          // 功能网格
          Grid() {
            GridItem() {
              this.buildGridItem('plan_icon', '学习计划', 'rgba(255, 107, 107, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/study/plan' });
              })
            }

            GridItem() {
              this.buildGridItem('word_icon', '单词背诵', 'rgba(102, 126, 234, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/study/word' });
              })
            }

            GridItem() {
              this.buildGridItem('timer', '考研倒计时', 'rgba(17, 153, 142, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/examTimer/index' });
              })
            }

            GridItem() {
              this.buildGridItem('video_icon', '视频学习', 'rgba(252, 74, 26, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/study/video' });
              })
            }

            GridItem() {
              this.buildGridItem('audio_icon', '音频学习', 'rgba(247, 183, 51, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/study/audio' });
              })
            }

            GridItem() {
              this.buildGridItem('reading_icon', '每日阅读', 'rgba(56, 239, 125, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/study/reading' });
              })
            }

            GridItem() {
              this.buildGridItem('image_icon', '图片中心', 'rgba(156, 39, 176, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/study/gallery' });
              })
            }

            GridItem() {
              this.buildGridItem('todo_icon', '学习待办', 'rgba(33, 150, 243, 0.8)', () => {
                router.pushUrl({ url: 'pages/view/study/todo' });
              })
            }
          }
          .width('100%')
          .height(220)
          .columnsTemplate('1fr 1fr 1fr 1fr')
          .rowsTemplate('1fr 1fr')
          .columnsGap(10)
          .rowsGap(10)
          .padding({ left: 15, right: 15 })
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .padding({ top: 10, bottom: 10 })

        // 快捷入口卡片
        Column({ space: 10 }) {
          Text('快捷入口')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .width('100%')
            .margin({ left: 15, bottom: 5 })

          Column() {
            Row() {
              Column({ space: 5 }) {
                Text('记账功能')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')

                Text('快速记录每日收支')
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Image($r('app.media.book'))
                .width(40)
                .height(40)
                .fillColor('#FF6B6B')
            }
            .width('100%')
            .padding(15)
            .backgroundColor('#FFF5F5')
            .borderRadius(12)
            .onClick(() => {
              // 切换到记账Tab
              router.pushUrl({ url: 'pages/view/book/index' });
            })
          }
          .padding({ left: 15, right: 15 })

          Column() {
            Row() {
              Column({ space: 5 }) {
                Text('我的')
                  .fontSize(15)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')

                Text('查看个人信息和管理账号')
                  .fontSize(12)
                  .fontColor('#999999')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Image($r('app.media.user'))
                .width(40)
                .height(40)
                .fillColor('#667eea')
            }
            .width('100%')
            .padding(15)
            .backgroundColor('#F5F7FF')
            .borderRadius(12)
            .onClick(() => {
              router.pushUrl({ url: 'pages/view/profile/index' });
            })
          }
          .padding({ left: 15, right: 15, bottom: 15 })
        }
        .width('100%')
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .margin({ bottom: 20 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
    .edgeEffect(EdgeEffect.Spring)
    .scrollBar(BarState.Off)
  }
}
