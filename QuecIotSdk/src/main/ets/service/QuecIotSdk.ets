import { common } from '@kit.AbilityKit'
import { QuecNetworkV2 } from '@quec-app-sdk/network-v2'
import { QuecCommonManager } from '@quec-app-sdk/common-tools'
import { IQuecSdkConfig, QuecSdkConfig } from '@quec-app-sdk/sdk-config'

export class QuecIotSdk {
  public static startWithConfig(context: common.ApplicationContext, serviceType: number,
    config: IQuecSdkConfig): void {
    QuecSdkConfig.getInstance().init(config)
    const commonManager = QuecCommonManager.getInstance()
    commonManager.init(context)
    if (!commonManager.configServiceType(serviceType) ||
      !commonManager.configUserDomain(config.userDomain) ||
      !commonManager.configDomainSecret(config.userDomainSecret)) {
      throw new Error('Failed to save SDK common configuration')
    }
    QuecNetworkV2.init()
  }
}
