import router from '@ohos.router';
import { loginUser, getCurrentUser } from '../../../utils/userManager';
import { promptAction } from '@kit.ArkUI';

@Entry
@Component
struct LoginPage {
  @State username: string = ''
  @State password: string = ''
  @State isLoading: boolean = false
  @State showPassword: boolean = false

  async aboutToAppear(): Promise<void> {
    let user = await getCurrentUser();
    if (user !== null) {
      router.replaceUrl({ url: 'pages/Index' });
    }
  }

  async handleLogin(): Promise<void> {
    if (this.username.trim() === '') {
      promptAction.showToast({ message: '请输入用户名', bottom: 300 });
      return;
    }
    if (this.password.trim() === '') {
      promptAction.showToast({ message: '请输入密码', bottom: 300 });
      return;
    }

    this.isLoading = true;
    try {
      await loginUser(this.username.trim(), this.password.trim());
      promptAction.showToast({ message: '登录成功', bottom: 300 });
      router.replaceUrl({ url: 'pages/Index' });
    } catch (error) {
      let err = error as Error;
      promptAction.showToast({ message: err.message, bottom: 300 });
    } finally {
      this.isLoading = false;
    }
  }

  build() {
    Stack() {
      // 渐变背景
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#FFB199', 0.0], ['#FF6B6B', 0.5], ['#FF0844', 1.0]]
        })

      // 装饰圆
      Column()
        .width(200)
        .height(200)
        .borderRadius(100)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: -50, y: -50 })

      Column()
        .width(150)
        .height(150)
        .borderRadius(75)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: '70%', y: '60%' })

      // 内容区域
      Column({ space: 25 }) {
        // Logo和标题
        Column({ space: 15 }) {
          Column() {
            Image($r('app.media.logo'))
              .width(80)
              .height(80)
          }
          .width(90)
          .height(90)
          .borderRadius(45)
          .backgroundColor('rgba(255, 255, 255, 0.9)')
          .justifyContent(FlexAlign.Center)
          .shadow({
            radius: 20,
            color: 'rgba(0, 0, 0, 0.2)',
            offsetX: 0,
            offsetY: 5
          })

          Text('学习助手')
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .shadow({
              radius: 10,
              color: 'rgba(0, 0, 0, 0.3)'
            })

          Text('登录您的账户')
            .fontSize(16)
            .fontColor('rgba(255, 255, 255, 0.9)')
        }
        .margin({ top: 80, bottom: 40 })

        // 输入框区域
        Column({ space: 15 }) {
          // 用户名输入框
          Row({ space: 12 }) {
            Image($r('app.media.user_icon'))
              .width(22)
              .height(22)
              .fillColor('#FFFFFF')

            TextInput({ placeholder: '请输入用户名', text: this.username })
              .width('100%')
              .height(50)
              .fontSize(16)
              .backgroundColor(Color.Transparent)
              .placeholderColor('rgba(255, 255, 255, 0.6)')
              .fontColor('#FFFFFF')
              .onChange((value: string) => {
                this.username = value;
              })
          }
          .padding({ left: 20, right: 20 })
          .backgroundColor('rgba(255, 255, 255, 0.2)')
          .borderRadius(25)

          // 密码输入框
          Row({ space: 12 }) {
            Image($r('app.media.password_icon'))
              .width(22)
              .height(22)
              .fillColor('#FFFFFF')

            if (this.showPassword) {
              TextInput({ placeholder: '请输入密码', text: this.password })
                .width('80%')
                .height(50)
                .fontSize(16)
                .backgroundColor(Color.Transparent)
                .placeholderColor('rgba(255, 255, 255, 0.6)')
                .fontColor('#FFFFFF')
                .onChange((value: string) => {
                  this.password = value;
                })
            } else {
              TextInput({ placeholder: '请输入密码', text: this.password })
                .width('80%')
                .height(50)
                .fontSize(16)
                .backgroundColor(Color.Transparent)
                .placeholderColor('rgba(255, 255, 255, 0.6)')
                .fontColor('#FFFFFF')
                .type(InputType.Password)
                .onChange((value: string) => {
                  this.password = value;
                })
            }

            Image(this.showPassword ? $r('app.media.eye_open') : $r('app.media.eye_close'))
              .width(22)
              .height(22)
              .fillColor('#FFFFFF')
              .onClick(() => {
                this.showPassword = !this.showPassword;
              })
          }
          .padding({ left: 20, right: 20 })
          .backgroundColor('rgba(255, 255, 255, 0.2)')
          .borderRadius(25)
        }
        .margin({ left: 30, right: 30 })

        // 登录按钮
        Button(this.isLoading ? '登录中...' : '登 录')
          .width('80%')
          .height(50)
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#FF6B6B')
          .backgroundColor('#FFFFFF')
          .borderRadius(25)
          .shadow({
            radius: 15,
            color: 'rgba(0, 0, 0, 0.2)',
            offsetX: 0,
            offsetY: 5
          })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleLogin();
          })
          .margin({ top: 20 })

        // 注册链接
        Row() {
          Text('还没有账户？')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.9)')

          Text('立即注册')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .onClick(() => {
              router.pushUrl({ url: 'pages/view/register/index' });
            })
        }
        .margin({ top: 30 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }
}
