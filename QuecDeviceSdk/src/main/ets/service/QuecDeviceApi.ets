import { IQuecPaaSListResponse, QuecApiUrl, QuecNetworkV2 } from '@quec-app-sdk/network-v2'

import { QuecDeviceListParamsModel } from '../model/QuecDeviceListParamsModel'
import { IQuecDeviceModel } from '../model/QuecDeviceModel'

export class QuecDeviceApi {
  public getDeviceList(params: QuecDeviceListParamsModel): Promise<IQuecPaaSListResponse<IQuecDeviceModel>> {
    return QuecNetworkV2.getClient().get<IQuecPaaSListResponse<IQuecDeviceModel>>({
      url: QuecApiUrl.paas('/v2/binding/enduserapi/userDeviceList'),
      params: params
    })
  }
}
