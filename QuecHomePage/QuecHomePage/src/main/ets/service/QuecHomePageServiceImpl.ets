import { HMServiceProvider } from '@hadss/hmrouter'
import { HOME_PAGE_SERVICE, IQuecHomePageService } from '@quec-app-business/home-page-api'

import { homePageBuilder } from '../components/HomePage/HomePageBuilder'

/** 主容器按服务名获取首页构建器，页面状态由首页组件持有。 */
@HMServiceProvider({ serviceName: HOME_PAGE_SERVICE })
export class QuecHomePageServiceImpl implements IQuecHomePageService {
  getPageBuilder(): WrappedBuilder<[]> {
    return wrapBuilder(homePageBuilder)
  }
}
