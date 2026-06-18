import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';

interface ReadingArticle {
  id: string;
  title: string;
  content: string;
  translation: string;
  difficulty: string;
  wordCount: number;
}

@Entry
@Component
struct ReadingPage {
  @State articles: ReadingArticle[] = [
    {
      id: '1',
      title: 'The Importance of Reading',
      content: 'Reading is one of the most important skills we can develop. It opens doors to new worlds, expands our vocabulary, and improves our critical thinking abilities. Whether we read for pleasure or for learning, books and articles provide us with knowledge that can transform our lives.',
      translation: '阅读是我们可以培养的最重要的技能之一。它打开了通往新世界的大门，扩展了我们的词汇量，并提高了我们的批判性思维能力。无论我们是为了娱乐还是学习而阅读，书籍和文章都为我们提供了可以改变我们生活的知识。',
      difficulty: '中等',
      wordCount: 68
    },
    {
      id: '2',
      title: 'Climate Change and Its Impact',
      content: 'Climate change is one of the most pressing challenges facing humanity today. Rising global temperatures have led to melting ice caps, rising sea levels, and extreme weather events. Scientists around the world are working together to find solutions to this global crisis.',
      translation: '气候变化是当今人类面临的最紧迫挑战之一。全球气温上升导致冰盖融化、海平面上升和极端天气事件。世界各地的科学家正在共同努力寻找应对这一全球危机的解决方案。',
      difficulty: '中等',
      wordCount: 52
    },
    {
      id: '3',
      title: 'The Benefits of Learning Languages',
      content: 'Learning a new language offers numerous benefits. It improves memory, enhances decision-making skills, and opens career opportunities. Moreover, being multilingual allows us to connect with people from different cultures and gain deeper understanding of the world.',
      translation: '学习一门新语言有很多好处。它能改善记忆力，提高决策能力，并开辟职业机会。此外，多语言能力使我们能够与来自不同文化的人建立联系，并更深入地了解世界。',
      difficulty: '简单',
      wordCount: 56
    }
  ]
  @State currentArticleIndex: number = 0
  @State showTranslation: boolean = false
  @State hasReadArticles: string[] = []

  getCurrentArticle(): ReadingArticle {
    return this.articles[this.currentArticleIndex];
  }

  markAsRead(): void {
    let articleId: string = this.getCurrentArticle().id;
    if (!this.hasReadArticles.includes(articleId)) {
      this.hasReadArticles.push(articleId);
    }
  }

  nextArticle(): void {
    this.markAsRead();
    if (this.currentArticleIndex < this.articles.length - 1) {
      this.currentArticleIndex++;
      this.showTranslation = false;
    } else {
      promptAction.showToast({ message: '已是最后一篇', bottom: 300 });
    }
  }

  prevArticle(): void {
    if (this.currentArticleIndex > 0) {
      this.currentArticleIndex--;
      this.showTranslation = false;
    } else {
      promptAction.showToast({ message: '已是第一篇', bottom: 300 });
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

        Text('每日阅读')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Text(`${this.currentArticleIndex + 1}/${this.articles.length}`)
          .fontSize(14)
          .fontColor('#999999')
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      Column() {
        // 文章信息
        Row() {
          Text(this.getCurrentArticle().difficulty)
            .fontSize(12)
            .fontColor('#FF6B6B')
            .padding({ left: 10, right: 10, top: 4, bottom: 4 })
            .backgroundColor('rgba(255, 107, 107, 0.1)')
            .borderRadius(10)

          Text(`${this.getCurrentArticle().wordCount} 词`)
            .fontSize(12)
            .fontColor('#999999')
            .margin({ left: 10 })

          Blank()

          if (this.hasReadArticles.includes(this.getCurrentArticle().id)) {
            Text('已读')
              .fontSize(12)
              .fontColor('#52C41A')
          }
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 15 })

        Scroll() {
          Column({ space: 20 }) {
            // 标题
            Text(this.getCurrentArticle().title)
              .fontSize(22)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .textAlign(TextAlign.Center)
              .width('100%')

            // 英文内容
            Column({ space: 10 }) {
              Text('原文')
                .fontSize(14)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')
                .width('100%')

              Text(this.getCurrentArticle().content)
                .fontSize(16)
                .fontColor('#333333')
                .lineHeight(26)
                .width('100%')
            }
            .width('100%')
            .padding(15)
            .backgroundColor('#FFFFFF')
            .borderRadius(12)

            // 翻译切换按钮
            Row() {
              Text(this.showTranslation ? '隐藏翻译' : '显示翻译')
                .fontSize(14)
                .fontColor('#FF6B6B')
                .onClick(() => {
                  this.showTranslation = !this.showTranslation;
                })
            }

            // 中文翻译
            if (this.showTranslation) {
              Column({ space: 10 }) {
                Text('译文')
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')
                  .width('100%')

                Text(this.getCurrentArticle().translation)
                  .fontSize(15)
                  .fontColor('#666666')
                  .lineHeight(24)
                  .width('100%')
              }
              .width('100%')
              .padding(15)
              .backgroundColor('#FFF9E6')
              .borderRadius(12)
            }
          }
          .padding(20)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        // 导航按钮
        Row({ space: 20 }) {
          Button('上一篇')
            .width('45%')
            .height(45)
            .fontSize(15)
            .backgroundColor('#F5F5F5')
            .fontColor('#666666')
            .borderRadius(22)
            .onClick(() => {
              this.prevArticle();
            })

          Button('下一篇')
            .width('45%')
            .height(45)
            .fontSize(15)
            .backgroundColor('#FF6B6B')
            .fontColor('#FFFFFF')
            .borderRadius(22)
            .onClick(() => {
              this.nextArticle();
            })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 15, bottom: 15 })
        .backgroundColor('#FFFFFF')
      }
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }
}
