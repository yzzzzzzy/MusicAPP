import { TitleBar } from '../components/TitleBar';
import { Screen } from '../models/Screen';
import { Router } from '@ohos.arkui.UIContext';
import router from '@ohos.router';
import Shared from '../models/Shared';
import { User } from '../models/Bean';
import { MyUtil } from '../models/MyUtil';

@Entry
@Component
struct Owner {
  @State username: string = ''
  @State uid: number = 0
  @State User: User = new User()
  async aboutToAppear() {
    //Screen.full(this)
    this.username = await Shared.get('username')
    let uid: string = await Shared.get('uid')
    //MyUtil.alert(uid)
    this.uid = parseInt(uid)
    this.User = await MyUtil.http('/getUser',{
      uid: this.uid
    })
  }

  build() {
    Column() {
      TitleBar({ title: '我的' })

      // 用户信息区域
      Column() {
        Row() {
          Image(this.User.logo) // 替换为你的头像资源
            .width(80)
            .height(80)
            .borderRadius(40)
            .margin({ right: 15 })

          Column() {
            Text(this.username)
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 5 })
            Text(this.User.status)
              .fontSize(14)
              .opacity(0.7)
          }
          .alignItems(HorizontalAlign.Start)
        }
        .padding(20)
        .backgroundColor('#FFFFFF')
        .borderRadius(12)
        .margin({
          top: 10,
          bottom: 20,
          left: 15,
          right: 15
        })
        .shadow({
          radius: 6,
          color: '#000000',
          offsetX: 1,
          offsetY: 1
        })

        // 功能菜单
        List() {
          ListItem() {
            Row() {
              Image($r('app.media.ic_cart')) // 订单图标
                .width(24)
                .height(24)
                .margin({ right: 15 })
              Text('我的订单')
                .fontSize(16)
                .onClick(async() =>{
                  router.pushUrl({  //打开新页面
                    url:'pages/Order',
                    params:{}
                  })
                })
              Blank()
            }.padding(15)
          }
          .borderRadius(8)
          .margin({ left: 15, right: 15, bottom: 10 })
          .backgroundColor('#FFFFFF')

          ListItem() {
            Row() {
              Image($r('app.media.ic_add_pic')) // 收藏图标
                .width(24)
                .height(24)
                .margin({ right: 15 })
              Text('我的收藏')
                .fontSize(16)
                .onClick(async() =>{
                  router.pushUrl({  //打开新页面
                    url:'pages/Collection',
                    params:{}
                  })
                })
              Blank()

            }
            .padding(15)
          }
          .borderRadius(8)
          .margin({ left: 15, right: 15, bottom: 10 })
          .backgroundColor('#FFFFFF')

          ListItem() {
            Row() {
              Image($r('app.media.ic_none')) // 设置图标
                .width(24)
                .height(24)
                .margin({ right: 30 })
              Text('设置')
                .fontSize(16)
                .onClick(async() =>{
                  router.pushUrl({  //打开新页面
                    url:'pages/Set',
                    params:{}
                  })
                })
              Blank()

            }
            .padding(15)
          }
          .borderRadius(8)
          .margin({ left: 15, right: 15, bottom: 10 })
          .backgroundColor('#FFFFFF')

          ListItem() {
            Row() {
              Image($r('app.media.icon')) // 帮助图标
                .width(24)
                .height(24)
                .margin({ right: 15 })
              Text('帮助与反馈')
                .fontSize(16)
              Blank()

            }
            .padding(15)
          }
          .borderRadius(8)
          .margin({ left: 15, right: 15 })
          .backgroundColor('#FFFFFF')
        }
        .layoutWeight(1)
        .width('100%')
        .margin({ top: 10 })
        .divider({ strokeWidth: 0 })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F5F5') // 背景色
    }
  }
}