import { HMServiceProvider } from '@hadss/hmrouter'
import { PERSONAL_CENTER_SERVICE, IQuecPersonalCenterService } from '@quec-app-business/personal-center-api'

import { personalCenterBuilder } from '../components/PersonalCenterPage/PersonalCenterBuilder'

@HMServiceProvider({ serviceName: PERSONAL_CENTER_SERVICE })
export class QuecPersonalCenterServiceImpl implements IQuecPersonalCenterService {
  getPageBuilder(): WrappedBuilder<[]> {
    return wrapBuilder(personalCenterBuilder)
  }
}
