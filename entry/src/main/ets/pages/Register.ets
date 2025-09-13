import { MyInput } from '../components/MyInput';
import { TitleBar } from '../components/TitleBar'
import { MyUtil } from '../models/MyUtil';
import { Screen } from '../models/Screen'
import { router } from '@kit.ArkUI';

@Entry
@Component
struct Owner {

  @State username: string = '';
  @State password: string = '';
  aboutToAppear() {
    //Screen.full(this)
  }

  build() {
    Column(){
      TitleBar({title:'注册'})  //
      Image($r('app.media.ic_yiqing')).width(150).height(150)
        .borderRadius(20).margin({bottom:30,top:50})
      MyInput({
        placeholder:'请输入账号',
        text : this.username,
        callback:(v:string)=>this.username=v,
      })
      MyInput({
        placeholder:'请输入密码',
        text : this.password,
        callback:(v:string)=>this.password=v,
      })
      Button('注册')
        .width(200)
        .height(50)
        .fontSize(25)
        .margin({top:50})
        .onClick(async ()=>{
          let resp:object = await MyUtil.http('/regist',{
            username: this.username,
            password: this.password,
            status : '用户'
          })
          if(resp['code'] == 1){
            MyUtil.alert('注册成功')
            router.pushUrl({
              url: 'pages/Login'
            })

          }else{
            MyUtil.alert('账号或密码格式错误，请重试')

          }
        })
    }
    .height('100%')
    .width('100%')
  }
}