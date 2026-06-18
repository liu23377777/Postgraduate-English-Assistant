import router from '@ohos.router';
import { registerUser } from '../../../utils/userManager';
import { promptAction } from '@kit.ArkUI';

@Entry
@Component
struct RegisterPage {
  @State username: string = ''
  @State password: string = ''
  @State confirmPassword: string = ''
  @State nickname: string = ''
  @State isLoading: boolean = false
  @State showPassword: boolean = false

  async handleRegister(): Promise<void> {
    if (this.username.trim() === '') {
      promptAction.showToast({ message: '请输入用户名', bottom: 300 });
      return;
    }
    if (this.username.length < 3) {
      promptAction.showToast({ message: '用户名至少3个字符', bottom: 300 });
      return;
    }
    if (this.password.trim() === '') {
      promptAction.showToast({ message: '请输入密码', bottom: 300 });
      return;
    }
    if (this.password.length < 6) {
      promptAction.showToast({ message: '密码至少6个字符', bottom: 300 });
      return;
    }
    if (this.password !== this.confirmPassword) {
      promptAction.showToast({ message: '两次密码输入不一致', bottom: 300 });
      return;
    }

    this.isLoading = true;
    try {
      await registerUser(this.username.trim(), this.password.trim(), this.nickname.trim());
      promptAction.showToast({ message: '注册成功', bottom: 300 });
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
          colors: [['#667eea', 0.0], ['#764ba2', 0.5], ['#6B8DD6', 1.0]]
        })

      // 装饰圆
      Column()
        .width(180)
        .height(180)
        .borderRadius(90)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: -60, y: '70%' })

      Column()
        .width(120)
        .height(120)
        .borderRadius(60)
        .backgroundColor('rgba(255, 255, 255, 0.1)')
        .position({ x: '75%', y: -30 })

      // 内容区域
      Column({ space: 20 }) {
        // 返回按钮和标题
        Row() {
          Image($r('app.media.back_arrow'))
            .width(24)
            .height(24)
            .fillColor('#FFFFFF')
            .onClick(() => {
              router.back();
            })

          Blank()

          Text('注册')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')

          Blank()
        }
        .width('85%')
        .margin({ top: 50, bottom: 20 })

        // Logo和标题
        Column({ space: 12 }) {
          Column() {
            Image($r('app.media.logo'))
              .width(60)
              .height(60)
          }
          .width(75)
          .height(75)
          .borderRadius(38)
          .backgroundColor('rgba(255, 255, 255, 0.9)')
          .justifyContent(FlexAlign.Center)
          .shadow({
            radius: 15,
            color: 'rgba(0, 0, 0, 0.2)',
            offsetX: 0,
            offsetY: 4
          })

          Text('创建新账户')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')

          Text('加入我们，开始智能记账')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.9)')
        }
        .margin({ bottom: 25 })

        // 输入框区域
        Column({ space: 12 }) {
          // 用户名输入框
          this.buildInput(this.username, '请输入用户名', (value: string) => {
            this.username = value;
          }, 'user_icon')

          // 昵称输入框
          this.buildInput(this.nickname, '请输入昵称（选填）', (value: string) => {
            this.nickname = value;
          }, 'nickname_icon')

          // 密码输入框
          this.buildPasswordInput(this.password, '请输入密码', (value: string) => {
            this.password = value;
          })

          // 确认密码输入框
          this.buildPasswordInput(this.confirmPassword, '请再次输入密码', (value: string) => {
            this.confirmPassword = value;
          })
        }
        .margin({ left: 25, right: 25 })

        // 注册按钮
        Button(this.isLoading ? '注册中...' : '注 册')
          .width('75%')
          .height(48)
          .fontSize(17)
          .fontWeight(FontWeight.Medium)
          .fontColor('#764ba2')
          .backgroundColor('#FFFFFF')
          .borderRadius(24)
          .shadow({
            radius: 12,
            color: 'rgba(0, 0, 0, 0.2)',
            offsetX: 0,
            offsetY: 4
          })
          .enabled(!this.isLoading)
          .onClick(() => {
            this.handleRegister();
          })
          .margin({ top: 20 })

        // 登录链接
        Row() {
          Text('已有账户？')
            .fontSize(14)
            .fontColor('rgba(255, 255, 255, 0.9)')

          Text('立即登录')
            .fontSize(14)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFFFFF')
            .onClick(() => {
              router.back();
            })
        }
        .margin({ top: 15 })
      }
      .width('100%')
    }
    .width('100%')
    .height('100%')
  }

  @Builder
  buildInput(value: string, placeholder: string, onChange: (value: string) => void, icon: string) {
    Row({ space: 12 }) {
      Image($r(`app.media.${icon}`))
        .width(20)
        .height(20)
        .fillColor('#FFFFFF')

      TextInput({ placeholder: placeholder, text: value })
        .width('100%')
        .height(48)
        .fontSize(15)
        .backgroundColor(Color.Transparent)
        .placeholderColor('rgba(255, 255, 255, 0.6)')
        .fontColor('#FFFFFF')
        .onChange(onChange)
    }
    .padding({ left: 18, right: 18 })
    .backgroundColor('rgba(255, 255, 255, 0.2)')
    .borderRadius(15)
  }

  @Builder
  buildPasswordInput(value: string, placeholder: string, onChange: (value: string) => void) {
    Row({ space: 12 }) {
      Image($r('app.media.password_icon'))
        .width(20)
        .height(20)
        .fillColor('#FFFFFF')

      TextInput({ placeholder: placeholder, text: value })
        .width('80%')
        .height(48)
        .fontSize(15)
        .backgroundColor(Color.Transparent)
        .placeholderColor('rgba(255, 255, 255, 0.6)')
        .fontColor('#FFFFFF')
        .type(InputType.Password)
        .onChange(onChange)

      Image(this.showPassword ? $r('app.media.eye_open') : $r('app.media.eye_close'))
        .width(20)
        .height(20)
        .fillColor('#FFFFFF')
        .onClick(() => {
          this.showPassword = !this.showPassword;
        })
    }
    .padding({ left: 18, right: 18 })
    .backgroundColor('rgba(255, 255, 255, 0.2)')
    .borderRadius(15)
  }
}
