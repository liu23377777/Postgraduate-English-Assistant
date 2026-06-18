import router from '@ohos.router';

@Entry
@Component
struct ImageDetailPage {
  @State title: string = ''
  @State imageName: string = ''
  @State imageScale: number = 1.0
  @State offsetX: number = 0
  @State offsetY: number = 0

  aboutToAppear() {
    // 获取路由传递的参数
    const params = router.getParams() as Record<string, Object>
    if (params) {
      this.title = params['title'] as string || ''
      this.imageName = params['imageName'] as string || ''
    }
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

        Text(this.title)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Blank()
          .width(24)
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      // 图片展示区域
      Stack() {
        Image($r(`app.media.${this.imageName}`))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Contain)
          .alt($r('app.media.image_icon'))  // 加载失败时显示占位图
      }
      .width('100%')
      .layoutWeight(1)
      .backgroundColor('#F5F5F5')
      .gesture(
        PinchGesture()
          .onActionEnd((event: GestureEvent) => {
            // 缩放处理
            this.imageScale *= event.scale
            if (this.imageScale < 0.5) {
              this.imageScale = 0.5
            }
            if (this.imageScale > 3.0) {
              this.imageScale = 3.0
            }
          })
      )

      // 底部操作栏
      Row({ space: 20 }) {
        Button('重置缩放')
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#FF6B6B')
          .borderRadius(20)
          .height(36)
          .onClick(() => {
            this.imageScale = 1.0
            this.offsetX = 0
            this.offsetY = 0
          })
      }
      .width('100%')
      .height(60)
      .padding({ left: 20, right: 20 })
      .justifyContent(FlexAlign.Center)
      .backgroundColor('#FFFFFF')
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
