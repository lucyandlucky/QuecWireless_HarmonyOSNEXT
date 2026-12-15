import { AbilityStage, common } from '@kit.AbilityKit';
import { QuecIotSdk, IQuecSdkConfig } from '@quec-app-sdk/iot-sdk'
import { QuecCommonManager } from '@quec-app-sdk/common-tools'
import { QLog } from '@quec-app-basic/log';
import { QuecOemConfigManager } from '@quec-app-basic/oem-app-config';
import { QuecRegion } from '@quec-app-basic/oem-app-config'

const TAG: string = 'QuecAbilityStage'

export default class QuecAbilityStage extends AbilityStage {
  onCreate(): void {
    const applicationContext: common.ApplicationContext = this.context.getApplicationContext()
    QLog.init(applicationContext)
    QLog.i(TAG, 'onCreate')
    try {
      const commonManager = QuecCommonManager.getInstance()
      commonManager.init(applicationContext)
      const savedRegion = commonManager.getServiceType(QuecRegion.CHINA)
      const config = QuecOemConfigManager.init(applicationContext, savedRegion)
      const region = config.region
      const network = QuecOemConfigManager.getNetwork(config.network, region)
      const sdkConfig: IQuecSdkConfig = {
        appId: config.configId.toString(),
        appVersion: config.appVersion,
        baseUrl: network.baseUrl,
        saasUrl: network.saasUrl,
        webSocketUrl: network.webSocketUrl,
        webSocketV2Url: network.webSocketV2Url,
        bootstrapUrl: network.bootstrapUrl,
        bootstrapPath: network.bootstrapPath,
        bootstrapToken: network.bootstrapToken,
        userDomain: network.userDomain,
        userDomainSecret: network.userDomainSecret,
        ssid: network.ssid,
        resetPswStid: network.resetPswStid,
        loginStid: network.loginStid,
        registerStid: network.registerStid,
        cancelStid: network.cancelStid,
        eaid: network.eaid,
        resetPswEtid: network.resetPswEtid,
        registerEtid: network.registerEtid,
        cancelEtid: network.cancelEtid
      }
      QuecIotSdk.startWithConfig(applicationContext, region, sdkConfig)
    } catch (error) {
      const failure = error instanceof Error ? error : new Error('Application initialization failed')
      QLog.e(TAG, failure.message)
      throw failure
    }
  }

  onDestroy(): void {
    QLog.close()
  }
}
