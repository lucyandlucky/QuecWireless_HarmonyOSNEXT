import { QuecOemBasicConfigModel } from './QuecOemBasicConfigModel'
import { QuecOemAppTab } from './QuecOemBusinessConfigModel'
import { QuecOemNetworkConfigModel } from './QuecOemNetworkConfigModel'
import { QuecRegion } from './QuecRegion'
import { QuecUserCenterConfigModel } from './QuecUserCenterConfigModel'

export interface IQuecOemAppConfig {
  readonly configId: number
  readonly appVersion: string
  readonly basic: QuecOemBasicConfigModel
  readonly region: QuecRegion
  readonly network: IQuecOemNetworkConfig
  readonly appTab: QuecOemAppTab
  readonly userCenter: QuecUserCenterConfigModel
}

export interface IQuecOemNetworkConfig {
  readonly china: QuecOemNetworkConfigModel
  readonly europe: QuecOemNetworkConfigModel
  readonly northAmerica: QuecOemNetworkConfigModel
}
