import { TabsPage } from './Layout/tab'
import { isLoggedIn } from '../utils/userManager';
import router from '@ohos.router';

@Entry
@Component
struct Index {
  async aboutToAppear(): Promise<void> {
    let loggedIn: boolean = await isLoggedIn();
    if (!loggedIn) {
      router.replaceUrl({ url: 'pages/view/login/index' });
    }
  }

  build() {
    Row() {
      TabsPage()
    }.width('100%').height('100%')
  }
}
