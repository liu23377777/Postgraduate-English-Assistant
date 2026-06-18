import router from '@ohos.router';
import { media } from '@kit.MediaKit';
import { common } from '@kit.AbilityKit';
import { BusinessError } from '@kit.BasicServicesKit';
import { promptAction } from '@kit.ArkUI';
import { audio } from '@kit.AudioKit';

interface AudioItem {
  id: string;
  title: string;
  description: string;
  duration: string;
  category: string;
  isPlaying: boolean;
  audioFileName: string;  // 音频文件名
}

@Entry
@Component
struct AudioStudyPage {
  @State audioList: AudioItem[] = [
    { id: '1', title: '考研英语听力真题01', description: '2024年考研英语一听力真题', duration: '25:00', category: '真题', isPlaying: false, audioFileName: 'audio_exam_01.mp3' },
    { id: '2', title: '考研英语听力真题02', description: '2024年考研英语二听力真题', duration: '25:00', category: '真题', isPlaying: false, audioFileName: 'audio_exam_02.mp3' },
    { id: '3', title: 'VOA慢速英语精听', description: '每日VOA慢速英语听力训练', duration: '15:30', category: '精听', isPlaying: false, audioFileName: 'voa_slow_english.mp3' },
    { id: '4', title: 'BBC新闻听力', description: 'BBC News听力练习', duration: '20:00', category: '泛听', isPlaying: false, audioFileName: 'bbc_news.mp3' },
    { id: '5', title: '考研高频词汇音频', description: '考研核心词汇跟读', duration: '30:00', category: '词汇', isPlaying: false, audioFileName: 'vocabulary_audio.mp3' },
    { id: '6', title: '英语口语跟读练习', description: '常用口语表达跟读', duration: '18:45', category: '口语', isPlaying: false, audioFileName: 'oral_practice.mp3' }
  ]
  @State selectedCategory: string = '全部'
  @State currentlyPlaying: string = ''
  @State volume: number = 0.8  // 音量值 (0.0-1.0)
  @State showVolumeControl: boolean = false  // 是否显示音量控制面板

  // AVPlayer 实例
  private avPlayer: media.AVPlayer | null = null
  private context: common.UIAbilityContext | null = null

  aboutToAppear() {
    this.context = getContext(this) as common.UIAbilityContext
  }

  aboutToDisappear() {
    // 页面销毁时释放播放器资源
    this.releasePlayer()
  }

  getCategories(): string[] {
    return ['全部', '真题', '精听', '泛听', '词汇', '口语'];
  }

  getFilteredAudios(): AudioItem[] {
    if (this.selectedCategory === '全部') {
      return this.audioList;
    }
    return this.audioList.filter((a: AudioItem) => a.category === this.selectedCategory);
  }

  // 释放播放器资源
  async releasePlayer() {
    if (this.avPlayer) {
      try {
        await this.avPlayer.release()
        this.avPlayer = null
      } catch (err) {
        console.error('释放播放器失败:', err)
      }
    }
  }

  // 初始化播放器
  async initPlayer(audioFileName: string): Promise<boolean> {
    try {
      console.info(`[AudioPlayer] 开始初始化播放器，文件: ${audioFileName}`)
      
      // 如果已有播放器，先释放
      await this.releasePlayer()

      // 创建新的播放器
      console.info('[AudioPlayer] 创建AVPlayer实例')
      this.avPlayer = await media.createAVPlayer()
      console.info('[AudioPlayer] AVPlayer创建成功')

      // 设置状态监听
      this.setAVPlayerCallback()

      // 获取 rawfile 中的音频文件
      if (this.context) {
        try {
          console.info(`[AudioPlayer] 尝试读取文件: ${audioFileName}`)
          const fileDescriptor = await this.context.resourceManager.getRawFd(audioFileName)
          console.info(`[AudioPlayer] 文件读取成功 - fd: ${fileDescriptor.fd}, offset: ${fileDescriptor.offset}, length: ${fileDescriptor.length}`)
          
          // 检查文件大小
          if (fileDescriptor.length === 0) {
            console.error('[AudioPlayer] 音频文件大小为0，文件为空')
            promptAction.showToast({
              message: '音频文件为空',
              duration: 3000
            })
            await this.releasePlayer()
            return false
          }
          
          console.info(`[AudioPlayer] 音频文件大小: ${(fileDescriptor.length / 1024).toFixed(2)} KB`)
          
          const avFileDescriptor: media.AVFileDescriptor = {
            fd: fileDescriptor.fd,
            offset: fileDescriptor.offset,
            length: fileDescriptor.length
          }
          this.avPlayer.fdSrc = avFileDescriptor
          console.info('[AudioPlayer] 文件描述符已设置到播放器')
        } catch (fileErr) {
          // 文件不存在或读取失败
          console.error('[AudioPlayer] 音频文件不存在或读取失败:', audioFileName, JSON.stringify(fileErr))
          promptAction.showToast({
            message: `音频文件 ${audioFileName} 不存在或读取失败`,
            duration: 3000
          })
          await this.releasePlayer()
          return false
        }
      } else {
        console.error('[AudioPlayer] Context为空')
        promptAction.showToast({
          message: '应用上下文初始化失败',
          duration: 2000
        })
        return false
      }

      console.info('[AudioPlayer] 播放器初始化完成，等待状态变化')
      return true
    } catch (err) {
      console.error('[AudioPlayer] 初始化播放器异常:', JSON.stringify(err))
      promptAction.showToast({
        message: '播放器初始化失败',
        duration: 2000
      })
      return false
    }
  }

  // 设置播放器回调
  setAVPlayerCallback() {
    if (!this.avPlayer) {
      console.error('[AudioPlayer] 设置回调失败: 播放器实例为空')
      return
    }

    // 错误监听
    this.avPlayer.on('error', (err: BusinessError) => {
      console.error(`[AudioPlayer] 播放器错误: code=${err.code}, message=${err.message}`)
      promptAction.showToast({
        message: `播放出错: ${err.message}`,
        duration: 2000
      })
      this.resetPlayState()
    })

    // 状态变化监听
    this.avPlayer.on('stateChange', async (state: string) => {
      console.info(`[AudioPlayer] 状态变化: ${state}`)
      try {
        switch (state) {
          case 'idle':
            console.info('[AudioPlayer] 空闲状态')
            break
          case 'initialized':
            // 初始化完成，设置音频渲染器信息
            console.info('[AudioPlayer] 已初始化，设置音频渲染器信息')
            // 设置音频流类型为音乐类型，确保正确的音量控制
            if (this.avPlayer) {
              this.avPlayer.audioRendererInfo = {
                usage: audio.StreamUsage.STREAM_USAGE_MUSIC,
                rendererFlags: 0
              }
            }
            console.info('[AudioPlayer] 音频渲染器信息已设置')
            // 准备播放
            console.info('[AudioPlayer] 开始准备播放')
            await this.avPlayer?.prepare()
            console.info('[AudioPlayer] prepare()调用完成')
            break
          case 'prepared':
            // 准备完成，设置音量并开始播放
            console.info('[AudioPlayer] 已准备就绪，设置音量并开始播放')
            // 设置音量
            console.info(`[AudioPlayer] 设置音量为${this.volume}`)
            await this.avPlayer?.setVolume(this.volume)
            console.info('[AudioPlayer] 音量设置完成')
            // 开始播放
            await this.avPlayer?.play()
            console.info('[AudioPlayer] play()调用完成')
            promptAction.showToast({
              message: '开始播放',
              duration: 1500
            })
            break
          case 'playing':
            console.info('[AudioPlayer] 正在播放')
            break
          case 'paused':
            console.info('[AudioPlayer] 已暂停')
            break
          case 'completed':
            // 播放完成
            console.info('[AudioPlayer] 播放完成')
            promptAction.showToast({
              message: '播放完成',
              duration: 1500
            })
            this.resetPlayState()
            break
          case 'stopped':
            console.info('[AudioPlayer] 已停止')
            break
          case 'released':
            console.info('[AudioPlayer] 已释放')
            break
          default:
            console.info(`[AudioPlayer] 未知状态: ${state}`)
        }
      } catch (err) {
        console.error(`[AudioPlayer] 状态处理错误 (${state}):`, JSON.stringify(err))
      }
    })
    
    // 音量变化监听
    this.avPlayer.on('volumeChange', (vol: number) => {
      console.info(`[AudioPlayer] 音量变化: ${vol}`)
    })
    
    // 音频时长监听
    this.avPlayer.on('durationUpdate', (duration: number) => {
      console.info(`[AudioPlayer] 音频时长: ${duration}ms (${(duration / 1000).toFixed(2)}秒)`)
      if (duration === 0) {
        console.error('[AudioPlayer] 音频时长为0，文件可能损坏')
        promptAction.showToast({
          message: '音频文件可能损坏',
          duration: 2000
        })
      }
    })
  }

  // 重置播放状态
  resetPlayState() {
    for (let i = 0; i < this.audioList.length; i++) {
      this.audioList[i].isPlaying = false
    }
    this.currentlyPlaying = ''
  }

  // 更新音量
  async updateVolume(newVolume: number) {
    this.volume = newVolume
    console.info(`[AudioPlayer] 音量更新为: ${this.volume}`)
    
    // 如果播放器已创建且正在播放，实时更新音量
    if (this.avPlayer) {
      try {
        await this.avPlayer.setVolume(this.volume)
        console.info('[AudioPlayer] 播放器音量已更新')
      } catch (err) {
        console.error('[AudioPlayer] 更新音量失败:', JSON.stringify(err))
      }
    }
  }

  // 切换播放/暂停
  async togglePlay(audio: AudioItem) {
    console.info(`[AudioPlayer] 点击播放按钮: ${audio.title}, 当前播放ID: ${this.currentlyPlaying}, 是否播放中: ${audio.isPlaying}`)
    
    // 如果点击的是当前正在播放的音频
    if (audio.id === this.currentlyPlaying && audio.isPlaying) {
      // 暂停播放
      if (this.avPlayer) {
        try {
          console.info('[AudioPlayer] 暂停当前播放')
          await this.avPlayer.pause()
          for (let i = 0; i < this.audioList.length; i++) {
            if (this.audioList[i].id === audio.id) {
              this.audioList[i].isPlaying = false
            }
          }
          console.info('[AudioPlayer] 暂停成功')
        } catch (err) {
          console.error('[AudioPlayer] 暂停失败:', JSON.stringify(err))
          promptAction.showToast({
            message: '暂停失败',
            duration: 1500
          })
        }
      }
      return
    }

    // 如果点击的是暂停的音频（之前播放过的）
    if (audio.id === this.currentlyPlaying && !audio.isPlaying) {
      // 继续播放
      if (this.avPlayer) {
        try {
          console.info('[AudioPlayer] 继续播放')
          await this.avPlayer.play()
          for (let i = 0; i < this.audioList.length; i++) {
            if (this.audioList[i].id === audio.id) {
              this.audioList[i].isPlaying = true
            }
          }
          console.info('[AudioPlayer] 继续播放成功')
        } catch (err) {
          console.error('[AudioPlayer] 继续播放失败:', JSON.stringify(err))
          promptAction.showToast({
            message: '继续播放失败',
            duration: 1500
          })
        }
      }
      return
    }

    // 播放新的音频
    // 先停止当前播放
    console.info('[AudioPlayer] 播放新音频，先重置状态')
    this.resetPlayState()

    // 显示加载提示
    promptAction.showToast({
      message: `正在加载: ${audio.title}`,
      duration: 1500
    })

    // 初始化并播放新音频
    console.info(`[AudioPlayer] 开始初始化播放器: ${audio.audioFileName}`)
    const success = await this.initPlayer(audio.audioFileName)
    console.info(`[AudioPlayer] 播放器初始化结果: ${success}`)
    
    if (success) {
      for (let i = 0; i < this.audioList.length; i++) {
        if (this.audioList[i].id === audio.id) {
          this.audioList[i].isPlaying = true
        }
      }
      this.currentlyPlaying = audio.id
      console.info(`[AudioPlayer] 当前播放ID已更新: ${this.currentlyPlaying}`)
    } else {
      console.error('[AudioPlayer] 播放器初始化失败，无法播放')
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

        Text('音频学习')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 音量控制按钮
        Image($r('app.media.audio_icon'))
          .width(24)
          .height(24)
          .fillColor('#333333')
          .onClick(() => {
            this.showVolumeControl = !this.showVolumeControl
          })
      }
      .width('100%')
      .height(50)
      .padding({ left: 15, right: 15 })
      .backgroundColor('#FFFFFF')

      // 音量控制面板
      if (this.showVolumeControl) {
        Column() {
          Row() {
            Text('音量')
              .fontSize(14)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
            
            Blank()
            
            Text(`${Math.round(this.volume * 100)}%`)
              .fontSize(14)
              .fontColor('#FF6B6B')
              .fontWeight(FontWeight.Bold)
          }
          .width('100%')
          .margin({ bottom: 10 })

          Row() {
            // 静音图标
            Image($r('app.media.audio_icon'))
              .width(20)
              .height(20)
              .fillColor('#999999')
              .opacity(this.volume === 0 ? 0.3 : 1)

            // 音量滑块
            Slider({
              value: this.volume * 100,
              min: 0,
              max: 100,
              step: 1,
              style: SliderStyle.OutSet
            })
              .blockColor('#FF6B6B')
              .trackColor('#E0E0E0')
              .selectedColor('#FF6B6B')
              .showSteps(false)
              .showTips(true)
              .onChange((value: number) => {
                this.updateVolume(value / 100)
              })
              .layoutWeight(1)
              .margin({ left: 10, right: 10 })

            // 最大音量图标
            Image($r('app.media.audio_icon'))
              .width(20)
              .height(20)
              .fillColor('#FF6B6B')
          }
          .width('100%')
        }
        .width('100%')
        .padding(15)
        .backgroundColor('#FFFFFF')
        .border({ width: { bottom: 1 }, color: '#E0E0E0' })
      }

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
          ForEach(this.getFilteredAudios(), (audio: AudioItem) => {
            this.buildAudioCard(audio)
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
  buildAudioCard(audio: AudioItem) {
    Column() {
      Row() {
        // 播放按钮
        Column() {
          Image(audio.isPlaying ? $r('app.media.pause_icon') : $r('app.media.play_icon'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
        }
        .width(50)
        .height(50)
        .backgroundColor(audio.isPlaying ? '#FF6B6B' : '#52C41A')
        .borderRadius(25)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.togglePlay(audio);
        })

        Column({ space: 6 }) {
          Text(audio.title)
            .fontSize(15)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Text(audio.description)
            .fontSize(12)
            .fontColor('#999999')
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })

          Row() {
            Text(audio.category)
              .fontSize(10)
              .fontColor('#FF6B6B')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .backgroundColor('rgba(255, 107, 107, 0.1)')
              .borderRadius(8)

            Text(audio.duration)
              .fontSize(11)
              .fontColor('#CCCCCC')
              .margin({ left: 10 })
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
        .margin({ left: 12 })
      }

      // 播放进度条（当正在播放时显示）
      if (audio.isPlaying) {
        Row() {
          Row()
            .width('30%')
            .height(3)
            .backgroundColor('#FF6B6B')
            .borderRadius(2)

          Row()
            .layoutWeight(1)
            .height(3)
            .backgroundColor('#E0E0E0')
            .borderRadius(2)
        }
        .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding(15)
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: 'rgba(0, 0, 0, 0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }
}
