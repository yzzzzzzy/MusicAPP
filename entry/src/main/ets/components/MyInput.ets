@Preview    //装饰器必须使用@Preview
@Component
export struct MyInput{//组件名和文件名保持一致
  @State placeholder:string = '请输入'
  @State text:string = ''
  @State isPassword:boolean = false // 是否为密码输入框
  callback = (v:string)=>{} //声明/定义 回调函数

  build(){
    TextInput({placeholder: this.placeholder, text:this.text})
      .borderWidth({bottom:1})
      .borderRadius(0)
      .borderColor('#ddd')
      .backgroundColor(Color.Transparent)
      .fontSize(25)
      .placeholderFont({size:25})
      .margin({top:20, left:20, right:20})
      .type(this.isPassword ? InputType.Password : InputType.Normal) // 根据isPassword设置输入类型
      .onChange(v=>this.callback(v))
  }
}