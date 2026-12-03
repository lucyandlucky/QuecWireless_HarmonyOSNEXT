import { AbilityStage, common } from '@kit.AbilityKit';
import { QLog } from '@quec/log';
import { QuecMmkvManager } from '@quec/mmkv';
import { QuecOemConfigManager } from '@quec/oem-app-config';

import { setupNetwork } from '../setup/network';
import { setupUserSdk } from '../setup/user';

const TAG: string = 'QuecAbilityStage'

export default class QuecAbilityStage extends AbilityStage {
  onCreate(): void {
    const applicationContext: common.ApplicationContext = this.context.getApplicationContext()
    QuecMmkvManager.init(applicationContext)
    QLog.init(applicationContext)
    QLog.i(TAG, 'onCreate')
    try {
      const config = QuecOemConfigManager.init(applicationContext)
      setupNetwork(config.configId, config.appVersion)
      setupUserSdk(config.network)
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
