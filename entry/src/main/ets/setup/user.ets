import { QuecOemNetworkConfigModel } from '@quec/oem-app-config'
import { QuecUserSdkConfig, QuecUserService } from '@quec/user-sdk'

export function setupUserSdk(network: QuecOemNetworkConfigModel): void {
  QuecUserService.init(new QuecUserSdkConfig(network.userDomain, network.userDomainSecret))
}
