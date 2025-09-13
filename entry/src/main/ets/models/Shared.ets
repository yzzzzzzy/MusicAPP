import { preferences } from '@kit.ArkData'

class Shared {
  private isInit: boolean = false
  pref: preferences.Preferences = Object()

  init(ctx: Context) {
    preferences.getPreferences(ctx, 'data')
      .then(object => this.pref = object)
      .catch(() => console.log('本地存储初始化失败'))
    this.isInit = true
  }

  async put(key: string, value: string) {
    if (!this.isInit) {
      return console.log('还没有开启本地存储')
    }
    await this.pref.put(key, value)
    await this.pref.flush()
  }

  async fetch(key: string) {
    if (!this.isInit) {
      return console.log('还没有开启本地存储')
    }
    return await this.pref.get(key, '')
  }

  async get(key: string) {
    return await this.fetch(key) + ''
  }
}

export default new Shared() as Shared