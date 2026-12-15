import { QLog } from '@quec-app-basic/log';
import { QuecOemConfigManager } from '@quec-app-basic/oem-app-config';

import { MainUiState } from './MainUiState';

const TAG: string = 'MainViewModel'

/** 读取 OEM Tab，保留配置顺序和完整字段。MainPage 按 title 绑定内置页面。 */
export class MainViewModel {
  readonly state: MainUiState = new MainUiState()
  private initialized: boolean = false

  public init(): void {
    if (this.initialized) {
      return
    }
    this.initialized = true
    this.state.tabs = QuecOemConfigManager.current.appTab.tabs
    QLog.i(TAG, `loaded ${this.state.tabs.length} tabs from config`)
  }

  public selectTab(index: number): void {
    this.state.selectedIndex = index
  }
}
