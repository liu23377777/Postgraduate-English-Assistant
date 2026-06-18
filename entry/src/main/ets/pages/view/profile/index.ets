import router from '@ohos.router';
import { promptAction } from '@kit.ArkUI';
import { UserInfo, getCurrentUser, logoutUser, getUserList, saveCurrentUser } from '../../../utils/userManager';
import { showDialog } from '../../../utils/confirmDialog';

@Entry
@Component
struct ProfilePage {
  @State userInfo: UserInfo | null = null
  @State userList: UserInfo[] = []

  async aboutToAppear(): Promise<void> {
    await this.loadUserInfo();
  }

  async loadUserInfo(): Promise<void> {
    this.userInfo = await getCurrentUser();
    let listData = await getUserList();
    this.userList = listData.users;
  }

  handleLogout(): void {
    showDialog('退出登录', '确定要退出当前账号吗？', async () => {
      await logoutUser();
      promptAction.showToast({ message: '已退出登录', bottom: 300 });
      router.replaceUrl({ url: 'pages/view/login/index' });
    });
  }

  handleSwitchAccount(): void {
    let otherUsers = this.userList.filter((user: UserInfo) => user.username !== this.userInfo?.username);
    if (otherUsers.length === 0) {
      promptAction.showToast({ message: '当前没有其他账号可切换', bottom: 300 });
      return;
    }

    // 构建按钮列表
    let btn1: AlertDialogButtonOptions = {
      value: otherUsers[0] ? (otherUsers[0].nickname || otherUsers[0].username) : '取消',
      action: async () => {
        if (otherUsers.length > 0) {
          await this.switchToUser(otherUsers[0]);
        }
      }
    };

    let btn2: AlertDialogButtonOptions = {
      value: '取消',
      action: () => {}
    };

    AlertDialog.show({
      title: '切换账号',
      message: '请选择要切换的账号',
      buttons: [btn1, btn2]
    });
  }

  async switchToUser(user: UserInfo): Promise<void> {
    await saveCurrentUser(user);
    this.userInfo = user;
    promptAction.showToast({ message: `已切换到 ${user.nickname || user.username}`, bottom: 300 });
    router.back();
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

        Text('我的')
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

      Scroll() {
        Column({ space: 15 }) {
          // 用户信息卡片
          this.buildUserInfoCard()

          // 功能列表
          this.buildFunctionList()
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
  buildUserInfoCard() {
    Column() {
      // 头像和用户名
      Row({ space: 15 }) {
        // 头像
        Column() {
          if (this.userInfo?.avatar) {
            Image(this.userInfo.avatar)
              .width(70)
              .height(70)
              .borderRadius(35)
              .objectFit(ImageFit.Cover)
          } else {
            Image($r('app.media.default_avatar'))
              .width(70)
              .height(70)
              .borderRadius(35)
          }
        }
        .backgroundColor('#FFFFFF')
        .borderRadius(35)
        .shadow({
          radius: 8,
          color: 'rgba(0, 0, 0, 0.1)',
          offsetX: 0,
          offsetY: 2
        })

        // 用户名和账号
        Column({ space: 8 }) {
          Text(this.userInfo?.nickname || this.userInfo?.username || '未登录')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Text(`账号: ${this.userInfo?.username || ''}`)
            .fontSize(14)
            .fontColor('#999999')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .padding(20)

      // 注册时间
      if (this.userInfo?.createTime) {
        Divider()
          .color('#EEEEEE')

        Row() {
          Text('注册时间')
            .fontSize(14)
            .fontColor('#999999')

          Blank()

          Text(new Date(this.userInfo.createTime).toLocaleDateString('zh-CN'))
            .fontSize(14)
            .fontColor('#666666')
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 12, bottom: 12 })
      }
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder
  buildFunctionList() {
    Column({ space: 0 }) {
      // 切换账号
      Row() {
        Row({ space: 12 }) {
          Image($r('app.media.switch_account_icon'))
            .width(22)
            .height(22)
            .fillColor('#FF6B6B')

          Text('切换账号')
            .fontSize(16)
            .fontColor('#333333')
        }

        Blank()

        Image($r('app.media.right_arrow'))
          .width(16)
          .height(16)
          .fillColor('#CCCCCC')
      }
      .width('100%')
      .padding(15)
      .onClick(() => {
        this.handleSwitchAccount();
      })

      Divider()
        .color('#F0F0F0')
        .margin({ left: 50 })

      // 退出登录
      Row() {
        Row({ space: 12 }) {
          Image($r('app.media.logout_icon'))
            .width(22)
            .height(22)
            .fillColor('#FF6B6B')

          Text('退出登录')
            .fontSize(16)
            .fontColor('#FF6B6B')
        }

        Blank()

        Image($r('app.media.right_arrow'))
          .width(16)
          .height(16)
          .fillColor('#CCCCCC')
      }
      .width('100%')
      .padding(15)
      .onClick(() => {
        this.handleLogout();
      })
    }
    .width('100%')
    .backgroundColor('#FFFFFF')
    .borderRadius(16)
    .shadow({
      radius: 10,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetX: 0,
      offsetY: 2
    })
    .margin({ bottom: 20 })
  }
}
