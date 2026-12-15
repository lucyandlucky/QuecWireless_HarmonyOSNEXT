import { HMRouter } from '@hadss/hmrouter';
import { getWindowInsetsState, WindowInsetsState } from '@quec-app-basic/basic-ui';
import { QuecHomePageServiceManager } from '@quec-app-business/home-page-api';
import { QLog } from '@quec-app-basic/log';
import { MainConstants } from '@quec-app-business/main-api';
import { QuecOemTab, QuecOemTabTitles } from '@quec-app-basic/oem-app-config';
import { QuecPersonalCenterServiceManager } from '@quec-app-business/personal-center-api';

import { MainTabBarItem } from '../components/MainTabBarItem/Index';
import { TabContentHost } from '../components/TabContentHost/Index';
import { MainUiState } from '../viewmodel/MainUiState';
import { MainViewModel } from '../viewmodel/MainViewModel';

const TAG: string = 'MainPage'
const TAB_BAR_CONTENT_HEIGHT: number = 56

/** 仅在 UI 层把原始 Tab 配置与页面绑定，配置模型不持有 UI 构建器。 */
class MainTabContent {
  readonly tab: QuecOemTab
  readonly page: WrappedBuilder<[]>

  constructor(tab: QuecOemTab, page: WrappedBuilder<[]>) {
    this.tab = tab
    this.page = page
  }
}

@HMRouter({ pageUrl: MainConstants.MAIN_ROUTE })
@ComponentV2
export struct MainPage {
  @Local private windowInsets: WindowInsetsState = getWindowInsetsState()
  private viewModel: MainViewModel = new MainViewModel()
  @Local private state: MainUiState = this.viewModel.state
  @Local private tabContents: MainTabContent[] = []
  private tabPagesInitialized: boolean = false

  private getPageForTab(tab: QuecOemTab): WrappedBuilder<[]> | undefined {
    if (tab.bizPanelId !== -1) {
      return undefined
    }
    switch (tab.title) {
      case QuecOemTabTitles.TAB1:
      case QuecOemTabTitles.TAB2:
        return QuecHomePageServiceManager.getInstance().getHomePageBuilder()
      case QuecOemTabTitles.TAB3:
        return QuecPersonalCenterServiceManager.getInstance().getPersonalCenterBuilder()
      default:
        return undefined
    }
  }

  private initTabPages(): void {
    if (this.tabPagesInitialized) {
      return
    }
    const contents: MainTabContent[] = []
    for (const tab of this.state.tabs) {
      const page: WrappedBuilder<[]> | undefined = this.getPageForTab(tab)
      if (page === undefined) {
        QLog.e(TAG, `no page for tab '${tab.title}', skipped`)
        continue
      }
      contents.push(new MainTabContent(tab, page))
    }
    this.tabContents = contents
    this.tabPagesInitialized = true
  }

  aboutToAppear(): void {
    this.viewModel.init()
    this.initTabPages()
  }

  @Builder
  TabBarBuilder(item: QuecOemTab, index: number) {
    MainTabBarItem({
      item: item,
      selected: index === this.state.selectedIndex,
      contentHeight: TAB_BAR_CONTENT_HEIGHT,
      bottomInset: this.windowInsets.bottom
    })
  }

  build() {
    Column() {
      Tabs({
        barPosition: BarPosition.End,
        index: this.state.selectedIndex
      }) {
        ForEach(
          this.tabContents,
          (content: MainTabContent, index: number) => {
            TabContent() {
              TabContentHost({ page: content.page })
            }
            .tabBar(this.TabBarBuilder(content.tab, index))
          },
          (_: MainTabContent, index: number) => index.toString()
        )
      }
      .scrollable(false)
      .animationDuration(0)
      .barHeight(TAB_BAR_CONTENT_HEIGHT + this.windowInsets.bottom)
      .barBackgroundColor($r('app.color.B2'))
      .onChange((index: number) => {
        this.viewModel.selectTab(index)
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.B1'))
  }
}
