// one.ets
import router from '@ohos.router';
import Shared from '../models/Shared';
import { MyUtil } from '../models/MyUtil';
import promptAction from '@ohos.promptAction';
import { MyInput } from '../components/MyInput';

@Entry
@Component
struct One {
  @State oldPassword: string = ''
  @State newPassword: string = ''
  @State confirmPassword: string = ''
  @State showChangePassword: boolean = false

  // 显示修改密码对话框
  showChangePasswordDialog() {
    this.showChangePassword = true
  }

  // 隐藏修改密码对话框
  hideChangePasswordDialog() {
    this.showChangePassword = false
    this.oldPassword = ''
    this.newPassword = ''
    this.confirmPassword = ''
  }

  // 修改密码
  async changePassword() {
    // 验证输入
    if (!this.oldPassword) {
      MyUtil.alert('请输入旧密码')
      return
    }
    if (!this.newPassword) {
      MyUtil.alert('请输入新密码')
      return
    }
    if (this.newPassword !== this.confirmPassword) {
      MyUtil.alert('两次输入的新密码不一致')
      return
    }

    try {
      // 获取当前用户ID
      const uid = await Shared.get('uid')
      if (!uid) {
        MyUtil.alert('用户信息异常，请重新登录')
        return
      }

      // 调用修改密码接口
      let resp: object = await MyUtil.http('/changePassword', {
        uid: uid,
        oldPassword: this.oldPassword,
        newPassword: this.newPassword
      })

      if (resp['code'] == 1) {
        MyUtil.alert('密码修改成功')
        this.hideChangePasswordDialog()
      } else {
        MyUtil.alert(resp['message'] || '密码修改失败')
      }
    } catch (error) {
      MyUtil.alert('修改密码失败，请重试')
    }
  }
  // 显示登出确认对话框
  showLogoutDialog() {
    promptAction.showDialog({
      title: '确认登出',
      message: '您确定要退出登录吗？',
      buttons: [
        {
          text: '取消',
          color: '#666666'
        },
        {
          text: '确定',
          color: '#ff0000'
        }
      ]
    }).then(data => {
      if (data.index === 1) { // 用户点击了确定
        this.logout()
      }
    })
  }

  // 执行登出操作
  async logout() {
    try {
      // 清除本地存储的用户信息
      await Shared.put('username', '')
      await Shared.put('uid', '')
      
      // 显示登出成功提示
      MyUtil.alert('已退出登录')
      
      // 跳转到登录页面，使用replaceUrl替换当前页面，防止用户返回
      router.replaceUrl({
        url: 'pages/Login'
      })
    } catch (error) {
      MyUtil.alert('登出失败，请重试')
    }
  }

  build() {
    Stack() {
      // 主界面
      Column() {
        Text('这是设置页面')
          .fontSize(24)
          .margin({ bottom: 50 })

        // 修改密码按钮
        Button('修改密码')
          .width(200)
          .height(50)
          .fontSize(18)
          .backgroundColor('#007DFF')
          .fontColor(Color.White)
          .margin({ bottom: 20 })
          .onClick(() => this.showChangePasswordDialog())

        // 登出按钮
        Button('退出登录')
          .width(200)
          .height(50)
          .fontSize(18)
          .backgroundColor('#ff4444')
          .fontColor(Color.White)
          .margin({ bottom: 30 })
          .onClick(() => this.showLogoutDialog())

        Button('返回')
          .onClick(() => router.back())
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)

      // 修改密码弹窗
      if (this.showChangePassword) {
        Column() {
          Column() {
            Text('修改密码')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .margin({ bottom: 20 })

            MyInput({
              placeholder: '请输入旧密码',
              text: this.oldPassword,
              isPassword: true,
              callback: (v: string) => this.oldPassword = v
            })

            MyInput({
              placeholder: '请输入新密码',
              text: this.newPassword,
              isPassword: true,
              callback: (v: string) => this.newPassword = v
            })

            MyInput({
              placeholder: '请确认新密码',
              text: this.confirmPassword,
              isPassword: true,
              callback: (v: string) => this.confirmPassword = v
            })

            Row() {
              Button('取消')
                .width(80)
                .height(40)
                .fontSize(16)
                .backgroundColor('#cccccc')
                .fontColor(Color.Black)
                .margin({ right: 20 })
                .onClick(() => this.hideChangePasswordDialog())

              Button('确定')
                .width(80)
                .height(40)
                .fontSize(16)
                .backgroundColor('#007DFF')
                .fontColor(Color.White)
                .onClick(() => this.changePassword())
            }
            .margin({ top: 30 })
          }
          .width(300)
          .padding(20)
          .backgroundColor(Color.White)
          .borderRadius(10)
          .shadow({
            radius: 10,
            color: '#00000020'
          })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#00000080')
        .justifyContent(FlexAlign.Center)
        .onClick(() => this.hideChangePasswordDialog()) // 点击背景关闭弹窗
      }
    }
    .width('100%')
    .height('100%')
  }
}