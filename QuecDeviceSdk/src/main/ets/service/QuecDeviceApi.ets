import { IQuecPaaSListResponse, QuecApiUrl, QuecNetwork } from '@quec-app-sdk/network'

import { QuecDeviceListParamsModel } from '../model/QuecDeviceListParamsModel'
import { IQuecDeviceModel } from '../model/QuecDeviceModel'

export class QuecDeviceApi {
  public getDeviceList(params: QuecDeviceListParamsModel): Promise<IQuecPaaSListResponse<IQuecDeviceModel>> {
    return QuecNetwork.getClient().get<IQuecPaaSListResponse<IQuecDeviceModel>>({
      url: QuecApiUrl.paas('/v2/binding/enduserapi/userDeviceList'),
      params: params
    })
  }
}
