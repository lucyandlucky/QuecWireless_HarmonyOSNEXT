import { IQuecPanelInfo } from '@quec-app-business/panel-api'
import { QuecRNBundleSource, IQuecRNLoadInfo } from '@quec-app-basic/rn-container'
import { RNOHCoreContext } from '@rnoh/react-native-openharmony'

export class PanelViewModel {
  readonly loadInfo: IQuecRNLoadInfo

  private createLoadInfo(info: IQuecPanelInfo): IQuecRNLoadInfo {
    const metroEnabled: boolean = true
    const coreContext = AppStorage.get<RNOHCoreContext>('RNOHCoreContext')
    const useMetro = metroEnabled && coreContext?.isDebugModeEnabled === true
    const initialProps: Record<string, string> = {}
    initialProps.device = JSON.stringify(info.device)

    const loadInfo: IQuecRNLoadInfo = {
      bundleId: 'device-panel',
      appKey: 'QuecRNAPP',
      bundleSource: useMetro ? QuecRNBundleSource.Metro : QuecRNBundleSource.Resource,
      bundlePath: useMetro ?
        'http://localhost:8081/index.bundle?platform=harmony&dev=true&minify=false' :
        'rn/device-panel/bundle.harmony.js',
      assetsDest: 'rn/device-panel/assets',
      initialProps: initialProps
    }
    return loadInfo
  }

  constructor(info: IQuecPanelInfo) {
    this.loadInfo = this.createLoadInfo(info)
  }
}
