import { HMRouterMgr } from '@hadss/hmrouter'

import { PERSONAL_CENTER_SERVICE, IQuecPersonalCenterService } from './QuecPersonalCenterService'

export class QuecPersonalCenterServiceManager {
  private static readonly instance: QuecPersonalCenterServiceManager = new QuecPersonalCenterServiceManager()

  private constructor() {
  }

  public static getInstance(): QuecPersonalCenterServiceManager {
    return QuecPersonalCenterServiceManager.instance
  }

  public getPersonalCenterBuilder(): WrappedBuilder<[]> | undefined {
    return HMRouterMgr.getService<IQuecPersonalCenterService>(PERSONAL_CENTER_SERVICE)?.getPageBuilder()
  }
}
