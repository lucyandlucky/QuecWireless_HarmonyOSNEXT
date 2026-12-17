import { QuecBaseViewModel } from '@quec-app-basic/mvvm'
import { QuecUserService } from '@quec-app-sdk/user-sdk'

import { LoginUiState } from './LoginUiState'

export class LoginViewModel extends QuecBaseViewModel {
  readonly state: LoginUiState = new LoginUiState()

  public get canSubmit(): boolean {
    return this.state.account.length >= 1 && this.state.password.length >= 6
  }

  public async login(): Promise<boolean> {
    try {
      this.showLoading()
      try {
        const account = this.state.account.trim()
        const service = QuecUserService.getInstance()
        if (account.includes('@')) {
          await service.loginByEmail(account, this.state.password)
        } else {
          await service.loginByPhone(account, this.state.password, '86')
        }
      } finally {
        await this.hideLoading()
      }
      return true
    } catch (error) {
      this.showToast((error as Error).message)
      return false
    }
  }
}
