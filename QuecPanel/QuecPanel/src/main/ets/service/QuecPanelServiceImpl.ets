import { HMRouterMgr, HMServiceProvider } from '@hadss/hmrouter'
import { PANEL_SERVICE, IQuecPanelInfo, IQuecPanelService } from '@quec-app-business/panel-api'
import { RN_PAGE_ROUTE } from '../constants/QuecPanelRoutes'

@HMServiceProvider({ serviceName: PANEL_SERVICE })
export class QuecPanelServiceImpl implements IQuecPanelService {
  public loadPanel(info: IQuecPanelInfo): void {
    HMRouterMgr.push({ pageUrl: RN_PAGE_ROUTE, param: info })
  }
}
