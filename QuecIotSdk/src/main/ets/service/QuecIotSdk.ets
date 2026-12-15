import { common } from '@kit.AbilityKit'
import { AxiosHeaders, QuecNetworkV2 } from '@quec/network-v2'
import { QuecCommonManager } from '@quec/common-tools'
import { IQuecSdkConfig, QuecSdkConfig } from '@quec/sdk-config'
import { QuecUserService } from '@quec/user-sdk'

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
    const headers = new AxiosHeaders()
    headers.set('appId', QuecSdkConfig.getInstance().current.appId)
    headers.set('appVersion', QuecSdkConfig.getInstance().current.appVersion)
    headers.set('appSystemType', 'harmony')
    QuecNetworkV2.init({ headers: headers })
    QuecUserService.init()
  }
}
