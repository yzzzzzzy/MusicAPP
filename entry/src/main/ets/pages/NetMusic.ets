import { TitleBar } from '../components/TitleBar'
import { MyUtil } from '../models/MyUtil'
import { Screen } from '../models/Screen'
import media from '@ohos.multimedia.media'
import router from '@ohos.router'

@Entry
@Component
struct NetMusic {
  @StorageLink('music') music: object = Object()
  @StorageLink('playlist') playlist: object[] = [] // 添加播放列表
  @State currentIndex: number = 0 // 当前歌曲在播放列表中的索引
  player: media.AVPlayer = Object()//音乐播放器组件AVPlayer
  @State duration: number = 0
  @State time: number = 0
  @State playing: boolean = true

  aboutToDisappear(): void {//关闭页面时调用
    if(this.player){
      this.player.stop()//停止音乐
      this.player.release()//让播放器消失，释放内存
      this.music = Object()//让这个变量变回初始状态
      PersistentStorage.DeleteProp('music')
    }
  }

  async aboutToAppear() {//打开页面时调用
    let params:object = router.getParams()//获取上一个页面的params
    if (!params){
      MyUtil.alert('上一个页面传参错误！')
      return
    }
    
    // 获取播放列表和当前索引
    if (params['playlist']) {
      this.playlist = params['playlist']
      this.currentIndex = params['currentIndex'] || 0
      console.log(`播放列表长度: ${this.playlist.length}, 当前索引: ${this.currentIndex}`)
    }
    
    let resp:object = await MyUtil.http('/music/single',{
      mid: params['mid']
    })
    console.log('API响应:', JSON.stringify(resp))
    
    // 检查API响应是否有效
    if (!resp || !resp['content']) {
      MyUtil.alert('获取音乐信息失败')
      return
    }
    
    this.music['url'] = resp['content']
    this.music['logo'] = resp['logo']
    this.music['title'] = resp['title'] || '未知歌曲'
    this.music['category'] = resp['category'] || '未知分类'
    
    this.player = await media.createAVPlayer() //等待创建
    this.player.url = this.music['url'] //播放器播放地址=这首歌地址
    this.player.on('stateChange', state => {
      switch (state) {
        case 'initialized':
          this.player.prepare()
          break
        case 'prepared':
          this.player.play()
          this.playing = true // 开始播放时更新状态
          break
        case 'completed':
          // 音乐播放完成时自动播放下一首
          this.playing = false
          this.autoPlayNext()
          break
      }
    })
    this.player.on('durationUpdate', duration => this.duration = duration)
    this.player.on('timeUpdate', time => this.time = time)
  }

  // 播放/暂停切换方法
  togglePlayPause() {
    if (this.playing) {
      this.player.pause()
    } else {
      this.player.play()
    }
    this.playing = !this.playing
  }

  // 自动播放下一首（播放完成时调用）
  async autoPlayNext() {
    if (this.playlist.length <= 1) {
      // 只有一首歌或没有播放列表时，不自动播放下一首
      MyUtil.alert('播放完成')
      return
    }
    
    // 延迟1秒后自动播放下一首
    setTimeout(async () => {
      await this.nextSong()
    }, 1000)
  }

  // 上一首
  async previousSong() {
    if (this.playlist.length === 0) {
      MyUtil.alert('播放列表为空')
      return
    }
    
    // 计算上一首的索引
    this.currentIndex = this.currentIndex > 0 ? this.currentIndex - 1 : this.playlist.length - 1
    console.log(`切换到上一首: 索引 ${this.currentIndex}, 歌曲 ${this.playlist[this.currentIndex]['title']}`)
    await this.loadSong(this.playlist[this.currentIndex])
  }

  // 下一首
  async nextSong() {
    if (this.playlist.length === 0) {
      MyUtil.alert('播放列表为空')
      return
    }
    
    // 计算下一首的索引
    this.currentIndex = this.currentIndex < this.playlist.length - 1 ? this.currentIndex + 1 : 0
    console.log(`切换到下一首: 索引 ${this.currentIndex}, 歌曲 ${this.playlist[this.currentIndex]['title']}`)
    await this.loadSong(this.playlist[this.currentIndex])
  }

  // 加载歌曲
  async loadSong(songInfo: object) {
    try {
      // 停止当前播放
      if (this.player) {
        this.player.stop()
        this.player.release()
      }

      // 获取新歌曲的详细信息
      let resp: object = await MyUtil.http('/music/single', {
        mid: songInfo['id'] // 数据库中的id字段作为mid参数传递
      })
      
      console.log('切换歌曲API响应:', JSON.stringify(resp))
      
      this.music['url'] = resp['content']
      this.music['logo'] = resp['logo']
      this.music['title'] = songInfo['title'] || resp['title'] || '未知歌曲'
      this.music['category'] = songInfo['category'] || resp['category'] || '未知分类'

      // 更新持久化存储
      PersistentStorage.PersistProp('music', {
        logo: this.music['logo'],
        url: this.music['url'],
        title: this.music['title'],
        category: this.music['category']
      })

      // 创建新的播放器
      this.player = await media.createAVPlayer()
      this.player.url = this.music['url']
      
      // 重置时间
      this.time = 0
      this.duration = 0
      
      this.player.on('stateChange', state => {
        switch (state) {
          case 'initialized':
            this.player.prepare()
            break
          case 'prepared':
            this.player.play()
            this.playing = true
            break
          case 'completed':
            // 音乐播放完成时自动播放下一首
            this.playing = false
            this.autoPlayNext()
            break
        }
      })
      
      this.player.on('durationUpdate', duration => this.duration = duration)
      this.player.on('timeUpdate', time => this.time = time)
      
      MyUtil.alert(`正在播放: ${this.music['title']}`)
      
    } catch (error) {
      MyUtil.alert('加载歌曲失败: ' + error)
      console.error('加载歌曲错误:', error)
    }
  }

  build() {
    Column(){
      TitleBar({title:'音乐播放'})
      
      // 歌曲封面
      Image(this.music['logo'])
        .width('80%')
        .height(300)
        .borderRadius(10)
        .margin({top: 20})
      
      // 歌曲信息
      Column() {
        Text(this.music['title'] || '未知歌曲')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.Black)
          .margin({top: 20})
        
        Text(this.music['category'] || '未知分类')
          .fontSize(16)
          .fontColor(Color.Gray)
          .margin({top: 5})
        
        // 播放列表信息
        if (this.playlist.length > 0) {
          Text(`${this.currentIndex + 1} / ${this.playlist.length}`)
            .fontSize(14)
            .fontColor(Color.Blue)
            .margin({top: 5})
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)

      // 进度条
      Slider({
        value: this.time,
        min: 0,
        max: this.duration,
        style: SliderStyle.OutSet
      }).margin({ top: 30, left: 20, right: 20 })
        .onChange((v, mode) => {
          if (mode == 2) {
            this.player.seek(v)
          }
        })

      // 时间显示
      Row() {
        Text(this.formatTime(this.time))
          .fontSize(12)
          .fontColor(Color.Gray)
        
        Blank()
        
        Text(this.formatTime(this.duration))
          .fontSize(12)
          .fontColor(Color.Gray)
      }
      .width('90%')
      .margin({top: 5})

      // 音乐控制按钮区域
      Row() {
        // 上一首按钮
        Button() {
          Image($r('app.media.ic_back'))
            .width(30)
            .height(30)
            .fillColor(Color.White)
        }
        .width(50)
        .height(50)
        .borderRadius(25)
        .backgroundColor(this.playlist.length > 1 ? Color.Gray : '#CCCCCC')
        .margin({right: 20})
        .enabled(this.playlist.length > 1)
        .onClick(() => {
          this.previousSong()
        })

        // 播放/暂停切换按钮
        Button() {
          Image(this.playing ? $r('app.media.pause') : $r('app.media.play'))
            .width(50)
            .height(50)
            .fillColor(Color.Black)
        }
        .width(60)
        .height(60)
        .borderRadius(30) // 圆形按钮
        .backgroundColor(Color.Transparent) // 透明背景
        .margin({left: 10, right: 10})
        .onClick(() => {
          this.togglePlayPause()
        })

        // 下一首按钮
        Button() {
          Image($r('app.media.ic_next'))
            .width(30)
            .height(30)
            .fillColor(Color.White)
        }
        .width(50)
        .height(50)
        .borderRadius(25)
        .backgroundColor(this.playlist.length > 1 ? Color.Gray : '#CCCCCC')
        .margin({left: 20})
        .enabled(this.playlist.length > 1)
        .onClick(() => {
          this.nextSong()
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .margin({top: 30})
    }
    .height('100%')
    .width('100%')
  }

  // 格式化时间显示
  formatTime(milliseconds: number): string {
    const totalSeconds = Math.floor(milliseconds / 1000)
    const minutes = Math.floor(totalSeconds / 60)
    const seconds = totalSeconds % 60
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`
  }
}