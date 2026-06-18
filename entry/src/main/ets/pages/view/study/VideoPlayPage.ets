import router from '@ohos.router';

interface VideoItem {
  id: string;
  title: string;
  description: string;
  videoResource?: Resource;    // 本地资源（可选）
  videoUrl?: string;           // 网络URL（可选）
  duration: string;
  category: string;
}

@Entry
@Component
struct VideoPlayPage {
  @State videoTitle: string = '视频播放';
  @State videoDescription: string = '';
  @State videoSource: Resource | string = '';
  @State isPlaying: boolean = false;
  @State currentTime: number = 0;
  @State duration: number = 0;
  
  private controller: VideoController = new VideoController();

  aboutToAppear(): void {
    // 在生命周期函数中获取路由参数
    const params = router.getParams() as Record<string, Object>;
    console.info('VideoPlayPage params: ' + JSON.stringify(params));
    
    if (params && Object.keys(params).length > 0) {
      this.videoTitle = params['title'] as string || '视频播放';
      this.videoDescription = params['description'] as string || '';
      
      // 优先使用网络URL，其次使用本地资源
      const videoUrl = params['videoUrl'] as string;
      const videoResource = params['videoResource'] as Resource;
      
      console.info('videoUrl: ' + videoUrl);
      console.info('videoResource: ' + videoResource);
      
      if (videoUrl) {
        this.videoSource = videoUrl;
      } else if (videoResource) {
        this.videoSource = videoResource;
      }
    } else {
      // 预览器环境：使用默认视频
      console.info('Using default video for preview');
      this.videoTitle = '预览视频';
      this.videoDescription = '这是预览器默认视频';
      this.videoSource = $rawfile('reading_skills.mp4');
    }
    
    console.info('Final videoSource: ' + this.videoSource);
  }

  formatTime(seconds: number): string {
    const min = Math.floor(seconds / 60);
    const sec = Math.floor(seconds % 60);
    return `${min.toString().padStart(2, '0')}:${sec.toString().padStart(2, '0')}`;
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

        Text(this.videoTitle)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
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

      // 视频播放器
      Stack() {
        if (this.videoSource) {
          Video({
            src: this.videoSource,
            controller: this.controller
          })
            .width('100%')
            .height(220)
            .controls(false)  // 使用自定义控制条
            .autoPlay(false)
            .objectFit(ImageFit.Contain)
            .onPrepared((e) => {
              this.duration = e.duration;
            })
            .onUpdate((e) => {
              this.currentTime = e.time;
            })
            .onFinish(() => {
              this.isPlaying = false;
            })
            .onClick(() => {
              // 点击视频切换播放/暂停
              if (this.isPlaying) {
                this.controller.pause();
              } else {
                this.controller.start();
              }
              this.isPlaying = !this.isPlaying;
            })

          // 播放按钮覆盖层
          if (!this.isPlaying) {
            Column() {
              Image($r('app.media.play_icon'))
                .width(50)
                .height(50)
                .fillColor('#FFFFFF')
            }
            .width(60)
            .height(60)
            .backgroundColor('rgba(0, 0, 0, 0.5)')
            .borderRadius(30)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              this.controller.start();
              this.isPlaying = true;
            })
          }
        } else {
          // 无视频资源时的占位
          Column() {
            Image($r('app.media.video_icon'))
              .width(60)
              .height(60)
              .fillColor('#999999')

            Text('视频资源未配置')
              .fontSize(14)
              .fontColor('#999999')
              .margin({ top: 10 })
          }
          .width('100%')
          .height(220)
          .justifyContent(FlexAlign.Center)
          .backgroundColor('#F0F0F0')
        }
      }
      .width('100%')
      .height(220)
      .backgroundColor('#000000')

      // 自定义播放控制条
      if (this.videoSource) {
        Column() {
          // 进度条
          Row() {
            Text(this.formatTime(this.currentTime))
              .fontSize(12)
              .fontColor('#666666')
              .width(45)

            Slider({
              value: this.currentTime,
              min: 0,
              max: this.duration,
              step: 1
            })
              .layoutWeight(1)
              .blockColor('#FF6B6B')
              .trackColor('#E0E0E0')
              .selectedColor('#FF6B6B')
              .onChange((value: number) => {
                this.controller.setCurrentTime(value);
                this.currentTime = value;
              })

            Text(this.formatTime(this.duration))
              .fontSize(12)
              .fontColor('#666666')
              .width(45)
          }
          .width('100%')
          .padding({ left: 10, right: 10 })

          // 控制按钮
          Row({ space: 30 }) {
            // 后退10秒
            Column() {
              Text('◀◀')
                .fontSize(16)
                .fontColor('#666666')

              Text('后退')
                .fontSize(10)
                .fontColor('#999999')
                .margin({ top: 4 })
            }
            .onClick(() => {
              const newTime = Math.max(0, this.currentTime - 10);
              this.controller.setCurrentTime(newTime);
              this.currentTime = newTime;
            })

            // 播放/暂停
            Column() {
              Image(this.isPlaying ? $r('app.media.pause_icon') : $r('app.media.play_icon'))
                .width(24)
                .height(24)
                .fillColor('#FF6B6B')
            }
            .width(50)
            .height(50)
            .justifyContent(FlexAlign.Center)
            .onClick(() => {
              if (this.isPlaying) {
                this.controller.pause();
              } else {
                this.controller.start();
              }
              this.isPlaying = !this.isPlaying;
            })

            // 前进10秒
            Column() {
              Text('▶▶')
                .fontSize(16)
                .fontColor('#666666')

              Text('前进')
                .fontSize(10)
                .fontColor('#999999')
                .margin({ top: 4 })
            }
            .onClick(() => {
              const newTime = Math.min(this.duration, this.currentTime + 10);
              this.controller.setCurrentTime(newTime);
              this.currentTime = newTime;
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .padding({ top: 10, bottom: 10 })
        }
        .width('100%')
        .padding({ top: 10, bottom: 10 })
        .backgroundColor('#FFFFFF')
      }

      // 视频简介
      Column() {
        Text(this.videoTitle)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ bottom: 10 })

        Text(this.videoDescription)
          .fontSize(14)
          .fontColor('#666666')
          .lineHeight(22)
      }
      .width('100%')
      .padding(15)
      .margin({ top: 10 })
      .backgroundColor('#FFFFFF')
      .borderRadius(12)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
