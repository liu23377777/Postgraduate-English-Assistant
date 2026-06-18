import router from '@ohos.router';

interface GalleryItem {
  id: string;
  title: string;
  description: string;
  category: string;
  imageName: string;  // 添加图片资源名称
}

@Entry
@Component
struct ImageGalleryPage {
  @State currentCategory: string = '全部'
  @State galleryList: GalleryItem[] = [
    { id: '1', title: '考研英语高频词汇', description: '考研核心词汇汇总表', category: '词汇', imageName: 'vocabulary' },
    { id: '2', title: '语法结构图解', description: '考研英语语法知识点', category: '语法', imageName: 'grammar' },
    { id: '3', title: '阅读技巧总结', description: '阅读理解解题方法', category: '技巧', imageName: 'reading_tips' },
    { id: '4', title: '写作模板大全', description: '各类作文模板参考', category: '写作', imageName: 'writing_template' },
    { id: '5', title: '真题高频考点', description: '历年真题考点分析', category: '真题', imageName: 'exam_points' },
    { id: '6', title: '长难句解析', description: '经典长难句分析', category: '语法', imageName: 'long_sentences' },
    { id: '7', title: '翻译技巧汇总', description: '翻译题型解题思路', category: '技巧', imageName: 'translation' },
    { id: '8', title: '完形填空高频词', description: '完形填空必备词汇', category: '词汇', imageName: 'cloze_words' }
  ]

  getCategories(): string[] {
    return ['全部', '词汇', '语法', '技巧', '写作', '真题'];
  }

  getFilteredList(): GalleryItem[] {
    if (this.currentCategory === '全部') {
      return this.galleryList;
    }
    return this.galleryList.filter((item: GalleryItem) => item.category === this.currentCategory);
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

        Text('图片中心')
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
              .fontColor(this.currentCategory === category ? '#FFFFFF' : '#666666')
              .padding({ left: 15, right: 15, top: 6, bottom: 6 })
              .backgroundColor(this.currentCategory === category ? '#FF6B6B' : '#F0F0F0')
              .borderRadius(15)
              .onClick(() => {
                this.currentCategory = category;
              })
          })
        }
        .padding({ left: 15, right: 15 })
      }
      .width('100%')
      .height(50)
      .scrollBar(BarState.Off)

      // 图片网格
      Scroll() {
        Column({ space: 15 }) {
          // 第一行大图
          if (this.getFilteredList().length > 0) {
            Row({ space: 15 }) {
              this.buildImageCard(this.getFilteredList()[0], true)
              if (this.getFilteredList().length > 1) {
                this.buildImageCard(this.getFilteredList()[1], false)
              }
            }
            .width('100%')
          }

          // 第二行小图
          if (this.getFilteredList().length > 2) {
            Row({ space: 15 }) {
              ForEach(this.getFilteredList().slice(2, 6), (item: GalleryItem) => {
                this.buildSmallImageCard(item)
              })
            }
            .width('100%')
          }

          // 更多图片
          if (this.getFilteredList().length > 6) {
            Row({ space: 15 }) {
              ForEach(this.getFilteredList().slice(6), (item: GalleryItem) => {
                this.buildSmallImageCard(item)
              })
            }
            .width('100%')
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
  buildImageCard(item: GalleryItem, isLeft: boolean) {
    Column() {
      // 显示实际图片
      Image($r(`app.media.${item.imageName}`))
        .width(isLeft ? '60%' : '38%')
        .height(isLeft ? 180 : 120)
        .objectFit(ImageFit.Cover)
        .borderRadius({ topLeft: 12, topRight: 12 })
        .alt($r('app.media.image_icon'))  // 图片加载失败时显示占位图

      Column({ space: 5 }) {
        Text(item.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(item.description)
          .fontSize(11)
          .fontColor('#999999')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width(isLeft ? '60%' : '38%')
      .padding(10)
      .alignItems(HorizontalAlign.Start)
    }
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 2
    })
    .onClick(() => {
      // 跳转到图片详情页
      router.pushUrl({
        url: 'pages/view/study/imageDetail',
        params: {
          title: item.title,
          imageName: item.imageName
        }
      });
    })
  }

  @Builder
  buildSmallImageCard(item: GalleryItem) {
    Column() {
      // 显示实际图片
      Image($r(`app.media.${item.imageName}`))
        .width('100%')
        .height(100)
        .objectFit(ImageFit.Cover)
        .borderRadius({ topLeft: 12, topRight: 12 })
        .alt($r('app.media.image_icon'))

      Column({ space: 3 }) {
        Text(item.title)
          .fontSize(12)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(item.category)
          .fontSize(10)
          .fontColor('#FF6B6B')
      }
      .width('100%')
      .padding(8)
      .alignItems(HorizontalAlign.Start)
    }
    .width('48%')
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 6,
      color: 'rgba(0, 0, 0, 0.06)',
      offsetX: 0,
      offsetY: 1
    })
    .onClick(() => {
      // 跳转到图片详情页
      router.pushUrl({
        url: 'pages/view/study/imageDetail',
        params: {
          title: item.title,
          imageName: item.imageName
        }
      });
    })
  }
}
