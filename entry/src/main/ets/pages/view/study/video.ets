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
struct VideoStudyPage {
  @State videoList: VideoItem[] = [
    { 
      id: '1', 
      title: '考研英语阅读技巧',
      description: '掌握阅读理解的解题技巧', 
      duration: '45:30', 
      category: '阅读',
      // 使用本地资源（需要将视频文件放入 rawfile 目录）
      videoResource: $rawfile('reading_skills.mp4')
    },
    { 
      id: '2', 
      title: '考研英语写作模板',
      description: '高分作文模板汇总', 
      duration: '38:15', 
      category: '写作',
      videoResource: $rawfile('writing.mp4')
    },
    { 
      id: '3', 
      title: '考研英语词汇精讲',
      description: '核心词汇记忆方法', 
      duration: '52:00', 
      category: '词汇',
      videoResource: $rawfile('words.mp4')
    },
    { 
      id: '4', 
      title: '考研英语翻译技巧',
      description: '翻译题型解题策略', 
      duration: '40:20', 
      category: '翻译',
      // 使用网络URL
      videoResource: $rawfile('translation.mp4')
    },
    { 
      id: '5', 
      title: '完形填空技巧',
      description: '完形填空高效解题', 
      duration: '35:45', 
      category: '完型',
      videoResource: $rawfile('wanxing.mp4')
    },
    { 
      id: '6', 
      title: '新题型解题方法',
      description: '新题型专项突破', 
      duration: '42:10', 
      category: '新题型',
     videoResource: $rawfile('new.mp4')
    }
  ]
  @State selectedCategory: string = '全部'

  getCategories(): string[] {
    return ['全部', '阅读', '写作', '词汇', '翻译', '完型', '新题型'];
  }

  getFilteredVideos(): VideoItem[] {
    if (this.selectedCategory === '全部') {
      return this.videoList;
    }
    return this.videoList.filter((v: VideoItem) => v.category === this.selectedCategory);
  }

  // 跳转到视频播放页面
  playVideo(video: VideoItem): void {
    console.info('playVideo called: ' + JSON.stringify({
      id: video.id,
      title: video.title,
      hasResource: !!video.videoResource,
      hasUrl: !!video.videoUrl
    }));
    
    router.pushUrl({
      url: 'pages/view/study/VideoPlayPage',
      params: {
        id: video.id,
        title: video.title,
        description: video.description,
        videoResource: video.videoResource,
        videoUrl: video.videoUrl,
        duration: video.duration,
        category: video.category
      }
    }).then(() => {
      console.info('Router pushUrl success');
    }).catch((err: Error) => {
      console.error('Router pushUrl failed: ' + err.message);
    });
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

        Text('视频学习')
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

      // 分类筛选
      Scroll() {
        Row({ space: 10 }) {
          ForEach(this.getCategories(), (category: string) => {
            Text(category)
              .fontSize(14)
              .fontColor(this.selectedCategory === category ? '#FFFFFF' : '#666666')
              .padding({ left: 15, right: 15, top: 6, bottom: 6 })
              .backgroundColor(this.selectedCategory === category ? '#FF6B6B' : '#F0F0F0')
              .borderRadius(15)
              .onClick(() => {
                this.selectedCategory = category;
              })
          })
        }
        .padding({ left: 15, right: 15 })
      }
      .width('100%')
      .height(50)
      .scrollBar(BarState.Off)

      Scroll() {
        Column({ space: 15 }) {
          ForEach(this.getFilteredVideos(), (video: VideoItem) => {
            this.buildVideoCard(video)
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
  buildVideoCard(video: VideoItem) {
    Row() {
      // 视频缩略图
      Stack() {
        Column()
          .width(120)
          .height(75)
          .backgroundColor('#E0E0E0')
          .borderRadius(10)

        // 播放图标
        Column() {
          Image($r('app.media.play_icon'))
            .width(30)
            .height(30)
            .fillColor('#FFFFFF')
        }
        .width(40)
        .height(40)
        .backgroundColor('rgba(0, 0, 0, 0.6)')
        .borderRadius(20)
        .justifyContent(FlexAlign.Center)
      }
      .width(120)
      .height(75)
      .alignContent(Alignment.Center)

      Column({ space: 8 }) {
        Text(video.title)
          .fontSize(15)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(video.description)
          .fontSize(12)
          .fontColor('#999999')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row() {
          Text(video.category)
            .fontSize(10)
            .fontColor('#FF6B6B')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .backgroundColor('rgba(255, 107, 107, 0.1)')
            .borderRadius(8)

          Blank()

          Text(video.duration)
            .fontSize(11)
            .fontColor('#CCCCCC')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })
    }
    .width('100%')
    .padding(10)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      this.playVideo(video);
    })
  }
}
