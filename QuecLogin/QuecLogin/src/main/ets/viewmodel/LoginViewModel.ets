import { QuecBaseViewModel } from '@quec-app-basic/mvvm'
import { QuecUserService } from '@quec-app-sdk/user-sdk'

@ObservedV2
export class LoginViewModel extends QuecBaseViewModel {
  @Trace account: string = ''
  @Trace password: string = ''
  @Trace hasAgreedPolicy: boolean = false

  public get canSubmit(): boolean {
    return this.account.length >= 1 && this.password.length >= 6
  }

  public async login(): Promise<boolean> {
    try {
      this.showLoading()
      try {
        const account = this.account.trim()
        if (account.includes('@')) {
          await QuecUserService.getInstance().loginByEmail(account, this.password)
        } else {
          await QuecUserService.getInstance().loginByPhone(account, this.password, '86')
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
