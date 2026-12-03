import { QuecOemAppTab } from './QuecOemBusinessConfigModel'
import { QuecOemNetworkConfigModel } from './QuecOemNetworkConfigModel'
import { QuecRegion } from './QuecRegion'
import { QuecUserCenterConfigModel } from './QuecUserCenterConfigModel'

export interface IQuecOemAppConfig {
  readonly configId: number
  readonly appVersion: string
  readonly region: QuecRegion
  readonly network: QuecOemNetworkConfigModel
  readonly appTab: QuecOemAppTab
  readonly userCenter: QuecUserCenterConfigModel
}
