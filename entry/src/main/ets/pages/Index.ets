import { TitleBar } from '../components/TitleBar'
import { Screen } from '../models/Screen'
import router from '@ohos.router'
import { Category, Music } from '../models/Bean'
import { MyUtil } from '../models/MyUtil'
import { MusicItem } from '../components/MusicItem'

@Entry
@Component
struct Index{
  @State categoryList: Category[] = []
  @State index: number = 0//下标index
  async aboutToAppear() { //主函数
    //Screen.full(this) //全屏显示
    this.categoryList = await MyUtil.http('/category')
  }
  build() {
    Column(){
      TitleBar({
        title:'首页',
        right:'我的',
        callback: ()=>router.pushUrl({
          url: 'pages/Owner'
        })
      })//标题栏
      Tabs(){
        ForEach(this.categoryList,(item:Category, i:number)=>{
          TabContent(){
            MyContent({cid: item.id})
          }.tabBar(this.Nav(item.category, i))
        })
      }.onChange(i=>this.index=i)
    }
    .height('100%')
    .width('100%')
  }
  @Builder //结构体内部组件
  Nav(category:string, i:number){
    Text(category)//在文本组件身上就可以随意改变样式
      .fontSize(this.index == i?22:20)
      .fontSize(this.index == i?$r('app.color.myblue'):Color.Black)
      .fontWeight(this.index==i?FontWeight.Bold:FontWeight.Normal)
      .padding(5)
      .borderWidth({bottom:2})
      .borderColor(this.index==i?$r('app.color.myblue'):Color.White)
  }
}

@Component
struct MyContent{
  @State isRefreshing: boolean = false // 下拉刷新
  @State cid: number = 0//传入的类别id
  @State musicList: Music[] = []
  async aboutToAppear() { //组件主函数aboutToAppear
    this.musicList = await MyUtil.http('/music/music',{
      cid: this.cid
    })
  }
  build() {
    Refresh({ refreshing: $$this.isRefreshing, offset: 120, friction: 100 }) {
    List(){
      ForEach(this.musicList, (item:Music)=>{
        ListItem(){
          MusicItem({
            music: item,
            callback: ()=>{
              // 保存当前歌曲信息
              PersistentStorage.PersistProp('music', {
                logo: item.logo,
                url: item.content,
                title: item.title,
                category: item.category
              })
              
              // 保存完整的播放列表
              PersistentStorage.PersistProp('playlist', this.musicList)
              
              // 找到当前歌曲在播放列表中的索引
              const currentIndex = this.musicList.findIndex(music => music.id === item.id)
              
              router.pushUrl({
                url: 'pages/NetMusic',
                params:{
                  mid: item.id,
                  currentIndex: currentIndex,
                  playlist: this.musicList
                }
              })
            }
          })
        }
      })
    }
    .width('100%')
    .height('100%')
    .padding({left:5,right:5})

    }.onRefreshing(() => {
      setTimeout(() => {
        this.aboutToAppear()
        this.isRefreshing = false
      }, 500)
    })
  }

}