import promptAction from '@ohos.promptAction'
import { PromptAction } from '@ohos.arkui.UIContext'
import { MyUtil } from '../models/MyUtil'
import { MyInput } from '../components/MyInput'
import { TitleBar } from '../components/TitleBar'
import { Screen } from '../models/Screen'
import router from '@ohos.router'
import Shared from '../models/Shared'

// import { Shared } from '../models/Shared'

//JS-->TS-->ArkTS语言
@Entry //@装饰器 @Entry表示页面
@Component//@ENtry不能独立存在，必须要结合@Component组件同时存在
struct Login {//struct可以描述一个UI模块
  @State username: string = ''
  @State password: string = ''
//我们在声明变量时，必须给定数据类型，在某些场合下也可以省略类型不写
  // char[] message = "Hello World";
  aboutToAppear() {//主函数
    //Screen.full(this)
  }
  build() {
    Column(){ //Column垂直容器，孩子上下排列
      TitleBar({title:'登录',show:false})
      Image($r('app.media.kiwifruit')).width(150).height(150)
        .borderRadius(20).margin({bottom:30,top:50})
      MyInput({
        placeholder: '请输入账号',
        text: this.username,
        callback: (v:string)=>this.username=v
      })
      MyInput({
        placeholder: '请输入密码',
        text: this.password,
        isPassword: true,
        callback: (v:string)=>this.password=v
      })
      Button('登录')
        .width(200)
        .height(50)
        .fontSize(25)
        .margin({top:50})
        .onClick(async ()=>{
          let resp: object = await MyUtil.http('/ellogin', {
            username: this.username,
            password: this.password,
            status: '用户'
          })
          if(resp['code'] == 1){
            MyUtil.alert('登陆成功')
            await Shared.put('username',resp['user'])
            await Shared.put('uid',resp['uid'])
            router.pushUrl({
              url: 'pages/Index'
            })
          }else{
            MyUtil.alert('用户名或密码错误')
          }
        })

      Button('注册')
        .width(200)
        .height(50)
        .fontSize(25)
        .margin({top:50})
        .onClick(()=>{
          router.pushUrl({
            url :'pages/Register'
          })
        })
    }
    .height('100%')
    .width('100%')
  }
}