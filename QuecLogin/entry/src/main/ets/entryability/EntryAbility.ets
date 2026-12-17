import { UIAbility } from '@kit.AbilityKit'
import { window } from '@kit.ArkUI'

export default class EntryAbility extends UIAbility {
  public onWindowStageCreate(windowStage: window.WindowStage): void {
    windowStage.loadContent('pages/AppRoot', (error) => {
      if (error.code) {
        console.error('Failed to load AppRoot: ' + error.message)
      }
    })
  }
}
