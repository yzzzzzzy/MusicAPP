// one.ets
import router from '@ohos.router';

@Entry
@Component
struct One {
  build() {
    Column() {
      Text('这是收藏页面')
        .fontSize(24)

      Button('返回')
        .onClick(() => router.back())
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}