import { IQuecRequestParams } from '@quec-app-sdk/network-v2'

export class QuecDeviceListParamsModel implements IQuecRequestParams {
  page: number = 1
  pageSize: number = 10
  isAssociation: boolean = false
  secondItemCode?: string | null
  /** 产品 Key 列表，多个值使用逗号分隔。 */
  pkList?: string | null
  deviceName?: string | null
}
