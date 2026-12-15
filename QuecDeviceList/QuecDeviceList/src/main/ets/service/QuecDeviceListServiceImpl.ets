import { HMServiceProvider } from '@hadss/hmrouter'
import { DEVICE_LIST_SERVICE, IQuecDeviceListService } from '@quec-app-business/device-list-api'

import { deviceListBuilder } from '../components/DeviceList/DeviceListBuilder'

@HMServiceProvider({ serviceName: DEVICE_LIST_SERVICE })
export class QuecDeviceListServiceImpl implements IQuecDeviceListService {
  getDeviceListBuilder(): WrappedBuilder<[]> {
    return wrapBuilder(deviceListBuilder)
  }
}
