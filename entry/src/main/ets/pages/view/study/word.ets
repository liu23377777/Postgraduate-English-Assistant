import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { Word, getWords, getUnmasteredWords, getWordStats, addWordRecord, addCustomWord, ReviewResult } from '../../../utils/wordManager';

// 单词统计数据接口
interface WordStatsData {
  total: number;
  mastered: number;
  learning: number;
}

@Entry
@Component
struct WordStudyPage {
  @State words: Word[] = []
  @State currentIndex: number = 0
  @State isFlipped: boolean = false
  @State stats: WordStatsData = { total: 0, mastered: 0, learning: 0 }
  @State isStartLearning: boolean = false
  @State isAddingWord: boolean = false
  @State newWord: string = ''
  @State newPhonetic: string = ''
  @State newMeaning: string = ''
  @State newExample: string = ''

  async aboutToAppear(): Promise<void> {
    await this.loadData();
  }

  async loadData(): Promise<void> {
    this.words = await getWords();
    let result: WordStatsData = await getWordStats() as WordStatsData;
    this.stats = result;
  }

  async startLearning(): Promise<void> {
    let unmastered: Word[] = await getUnmasteredWords();
    if (unmastered.length === 0) {
      promptAction.showToast({ message: '恭喜！所有单词已掌握', bottom: 300 });
      return;
    }
    this.words = unmastered;
    this.currentIndex = 0;
    this.isFlipped = false;
    this.isStartLearning = true;
  }

  async handleAddWord(): Promise<void> {
    if (!this.newWord.trim()) {
      promptAction.showToast({ message: '请输入单词', bottom: 300 });
      return;
    }
    if (!this.newMeaning.trim()) {
      promptAction.showToast({ message: '请输入释义', bottom: 300 });
      return;
    }

    await addCustomWord(
      this.newWord.trim(),
      this.newPhonetic.trim(),
      this.newMeaning.trim(),
      this.newExample.trim(),
      '自定义词库'
    );

    this.isAddingWord = false;
    this.newWord = '';
    this.newPhonetic = '';
    this.newMeaning = '';
    this.newExample = '';
    await this.loadData();
    promptAction.showToast({ message: '单词添加成功', bottom: 300 });
  }

  flipCard(): void {
    this.isFlipped = !this.isFlipped;
  }

  async markResult(remembered: boolean): Promise<void> {
    if (this.words.length === 0) return;

    let currentWord: Word = this.words[this.currentIndex];
    await addWordRecord(currentWord.id, remembered ? ReviewResult.REMEMBER : ReviewResult.FORGOT);

    if (this.currentIndex < this.words.length - 1) {
      this.currentIndex++;
      this.isFlipped = false;
    } else {
      this.isStartLearning = false;
      await this.loadData();
      promptAction.showToast({ message: '本轮学习完成！', bottom: 300 });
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
            if (this.isStartLearning) {
              this.isStartLearning = false;
            } else {
              router.back();
            }
          })

        Text('单词背诵')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        if (this.isStartLearning) {
          Blank()
            .width(32)
        } else {
          Text('添加')
            .fontSize(16)
            .fontColor('#FF6B6B')
            .onClick(() => {
              this.isAddingWord = !this.isAddingWord;
            })
        }
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      if (this.isStartLearning) {
        this.buildLearningView()
      } else {
        if (this.isAddingWord) {
          this.buildAddWordForm()
        }
        this.buildMainView()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F5F5F5')
  }

  @Builder
  buildAddWordForm() {
    Column({ space: 12 }) {
      Text('添加单词')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .width('100%')

      TextInput({ placeholder: '单词', text: this.newWord })
        .width('100%')
        .height(42)
        .onChange((value: string) => {
          this.newWord = value;
        })

      TextInput({ placeholder: '音标（选填）', text: this.newPhonetic })
        .width('100%')
        .height(42)
        .onChange((value: string) => {
          this.newPhonetic = value;
        })

      TextInput({ placeholder: '释义', text: this.newMeaning })
        .width('100%')
        .height(42)
        .onChange((value: string) => {
          this.newMeaning = value;
        })

      TextInput({ placeholder: '例句（选填）', text: this.newExample })
        .width('100%')
        .height(42)
        .onChange((value: string) => {
          this.newExample = value;
        })

      Row({ space: 10 }) {
        Button('取消')
          .width('48%')
          .height(40)
          .fontSize(14)
          .fontColor('#666666')
          .backgroundColor('#F5F5F5')
          .onClick(() => {
            this.isAddingWord = false;
          })

        Button('保存')
          .width('48%')
          .height(40)
          .fontSize(14)
          .fontColor('#FFFFFF')
          .backgroundColor('#FF6B6B')
          .onClick(() => {
            this.handleAddWord();
          })
      }
    }
    .width('100%')
    .padding(15)
    .backgroundColor('#FFFFFF')
    .margin({ bottom: 10 })
  }

  @Builder
  buildMainView() {
    Column({ space: 20 }) {
      // 统计卡片
      Column({ space: 15 }) {
        Text('学习进度')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('100%')

        Row({ space: 20 }) {
          Column() {
            Text(this.stats.total.toString())
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FF6B6B')

            Text('总单词')
              .fontSize(12)
              .fontColor('#999999')
          }
          .layoutWeight(1)

          Column() {
            Text(this.stats.learning.toString())
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#FFA500')

            Text('学习中')
              .fontSize(12)
              .fontColor('#999999')
          }
          .layoutWeight(1)

          Column() {
            Text(this.stats.mastered.toString())
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#52C41A')

            Text('已掌握')
              .fontSize(12)
              .fontColor('#999999')
          }
          .layoutWeight(1)
        }
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({
        radius: 10,
        color: 'rgba(0, 0, 0, 0.1)',
        offsetX: 0,
        offsetY: 2
      })

      // 开始学习按钮
      Button('开始学习')
        .width('100%')
        .height(50)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#FFFFFF')
        .backgroundColor('#FF6B6B')
        .borderRadius(25)
        .shadow({
          radius: 15,
          color: 'rgba(255, 107, 107, 0.4)',
          offsetX: 0,
          offsetY: 5
        })
        .onClick(() => {
          this.startLearning();
        })

      // 单词列表
      Column({ space: 10 }) {
        Text('单词列表')
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .width('100%')

        ForEach(this.words.slice(0, 10), (word: Word) => {
          Row() {
            Column({ space: 5 }) {
              Row({ space: 10 }) {
                Text(word.word)
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')

                Text(word.phonetic)
                  .fontSize(12)
                  .fontColor('#999999')
              }

              Text(word.meaning)
                .fontSize(12)
                .fontColor('#666666')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            if (word.mastered) {
              Text('已掌握')
                .fontSize(12)
                .fontColor('#52C41A')
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFFFF')
          .borderRadius(12)
        })
      }
      .width('100%')
      .margin({ top: 10 })
    }
    .padding(15)
    .layoutWeight(1)
  }

  @Builder
  buildLearningView() {
    Column({ space: 20 }) {
      // 进度指示
      Row() {
        Text(`第 ${this.currentIndex + 1} / ${this.words.length} 个`)
          .fontSize(14)
          .fontColor('#999999')

        Blank()

        Text(`${Math.round(((this.currentIndex + 1) / this.words.length) * 100)}%`)
          .fontSize(14)
          .fontColor('#FF6B6B')
          .fontWeight(FontWeight.Bold)
      }
      .width('100%')
      .padding({ left: 20, right: 20 })

      // 单词卡片
      Column() {
        if (!this.isFlipped) {
          Column({ space: 15 }) {
            Text(this.words[this.currentIndex].word)
              .fontSize(36)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')

            Text(this.words[this.currentIndex].phonetic)
              .fontSize(16)
              .fontColor('#999999')

            Text('点击卡片查看释义')
              .fontSize(14)
              .fontColor('#CCCCCC')
              .margin({ top: 20 })
          }
        } else {
          Column({ space: 15 }) {
            Text(this.words[this.currentIndex].word)
              .fontSize(28)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')

            Text(this.words[this.currentIndex].meaning)
              .fontSize(18)
              .fontColor('#666666')
              .textAlign(TextAlign.Center)

            if (this.words[this.currentIndex].example) {
              Text(this.words[this.currentIndex].example)
                .fontSize(14)
                .fontColor('#999999')
                .fontStyle(FontStyle.Italic)
                .textAlign(TextAlign.Center)
                .margin({ top: 10 })
            }
          }
        }
      }
      .width('85%')
      .height(250)
      .backgroundColor('#FFFFFF')
      .borderRadius(20)
      .justifyContent(FlexAlign.Center)
      .shadow({
        radius: 20,
        color: 'rgba(0, 0, 0, 0.1)',
        offsetX: 0,
        offsetY: 5
      })
      .onClick(() => {
        this.flipCard();
      })

      // 操作按钮
      if (this.isFlipped) {
        Row({ space: 20 }) {
          Button('不认识')
            .width('45%')
            .height(50)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('#FF4D4F')
            .borderRadius(25)
            .onClick(() => {
              this.markResult(false);
            })

          Button('记住了')
            .width('45%')
            .height(50)
            .fontSize(16)
            .fontColor('#FFFFFF')
            .backgroundColor('#52C41A')
            .borderRadius(25)
            .onClick(() => {
              this.markResult(true);
            })
        }
      } else {
        Button('显示释义')
          .width('60%')
          .height(45)
          .fontSize(16)
          .fontColor('#FFFFFF')
          .backgroundColor('#FF6B6B')
          .borderRadius(22)
          .onClick(() => {
            this.flipCard();
          })
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
  }
}
