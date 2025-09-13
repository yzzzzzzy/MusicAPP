import router from "@ohos.router"

@Preview
@Component
export struct TitleBar{
  @State title:string = '标题'
  @State right:string = ''
  @State show:boolean = true
  callback = ()=>{} //定义回调
  build() {
    Stack(){ //Stack栈/层叠容器 写在后面的组件在上层
      Text(this.title)
        .height(60)
        .width('100%')
        .textAlign(TextAlign.Center)//水平居中
        .fontWeight(FontWeight.Bold)//加粗
        .fontSize(28)
        .fontColor($r('app.color.myblue'))
      if (this.show) Image($r('app.media.ic_back'))
        .width(40)
        .height(40)
        .margin({left:10})
        .onClick(()=> router.back())//返回上页
      if (this.right) Text(this.right)
        .position({top:13,right:10})
        .fontSize(22)
        .padding(5)//内边距
        .onClick(()=>this.callback())
    }.width('100%').alignContent(Alignment.Start)//靠左
  }
}