import { HMRouterMgr } from '@hadss/hmrouter'

import { LoginConstants } from '../constants/LoginConstants'

export class QuecLoginService {
  private static readonly instance: QuecLoginService = new QuecLoginService()

  private constructor() {
  }

  public static getInstance(): QuecLoginService {
    return QuecLoginService.instance
  }

  public navigateToLogin(): void {
    // 保留栈顶用于替换，移除底下的已登录页面。
    const stack: NavPathStack | null = HMRouterMgr.getCurrentPathStack()
    if (stack !== null && stack.size() > 1) {
      const topIndex: number = stack.size() - 1
      const indexes: number[] = []
      for (let index: number = 0; index < topIndex; index++) {
        indexes.push(index)
      }
      stack.removeByIndexes(indexes)
    }
    HMRouterMgr.replace({ pageUrl: LoginConstants.LOGIN_ROUTE, animator: false })
  }
}
