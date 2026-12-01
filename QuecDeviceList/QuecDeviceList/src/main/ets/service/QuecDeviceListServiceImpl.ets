import { HMServiceProvider } from '@hadss/hmrouter'
import { DEVICE_LIST_SERVICE, IQuecDeviceListService } from '@quec/device-list-api'

import { deviceListBuilder } from '../builders/DeviceListBuilder'

@HMServiceProvider({ serviceName: DEVICE_LIST_SERVICE })
export class QuecDeviceListServiceImpl implements IQuecDeviceListService {
  getDeviceListBuilder(): WrappedBuilder<[]> {
    return wrapBuilder(deviceListBuilder)
  }
}
