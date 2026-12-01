import { HMRouterMgr } from '@hadss/hmrouter'

import { IQuecPanelInfo } from '../model/QuecPanelInfo'
import { PANEL_SERVICE, IQuecPanelService } from './QuecPanelService'

export class QuecPanelServiceManager {
  private static readonly instance: QuecPanelServiceManager = new QuecPanelServiceManager()

  private constructor() {
  }

  public static getInstance(): QuecPanelServiceManager {
    return QuecPanelServiceManager.instance
  }

  public loadPanel(info: IQuecPanelInfo): void {
    HMRouterMgr.getService<IQuecPanelService>(PANEL_SERVICE)?.loadPanel(info)
  }
}
