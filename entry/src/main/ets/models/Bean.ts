export class Category {
  id: number = 0
  category: string = ''
}

export class User {
  id: number
  username: string
  password: string
  status: string
  logo: string
}

export class Music {
  id: number = 0
  title: string = ''
  content: string = ''
  logo: string = ''
  ctime: string = ''
  price: number = 0
  cid: number = 0
  category: string = ''

}

export class MyObject {
  [propName: string]: any
}