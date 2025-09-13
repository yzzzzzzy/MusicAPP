import { Music } from "../models/Bean"

@Preview
@Component
export struct MusicItem{
  @State music:Music = new Music() //初始化 音乐对象
  callback = ()=>{} //声明回调函数
  build() {
    Row(){
      Image(this.music.logo)
        .width('24%')
        .height(80)
        .margin({right:10})
      Column(){
        Text(this.music.title).fontSize(22).margin({bottom:5})
          .fontWeight(FontWeight.Bold)
        Text('价格'+this.music.price+'元').fontSize(20)
        //不是音乐类别 或者 没有http
        if(this.music.category != '音乐' ||
            this.music.content.indexOf('http') == -1) {
          Text(this.music.content).fontSize(20)//显示正常字
        }else{
          Text('点击即可听歌').fontSize(20)//是音乐并且有http显示听歌
            .fontColor($r('app.color.myblue'))
          .onClick(()=>this.callback())
        }
      }
      .width('75%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding({left:5,right:5,top:10,bottom:10})
    .borderWidth({bottom:1})
    .borderColor('#ddd')
  }
}