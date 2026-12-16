/* eslint-disable */
import { HMLifecycleState, HMRouter, HMRouterMgr, IHMLifecycleOwner } from '@hadss/hmrouter';
import { common } from '@kit.AbilityKit';
import {
  getWindowInsetsState, IQuecDialogHandle, QuecDialog, QuecLoading, QuecTitleBar, QuecToast, WindowInsetsState
} from '@quec-app-basic/basic-ui';
import { QuecColorUtils } from '@quec-app-basic/foundation';
import { LoginConstants } from '@quec-app-business/login-api';
import { MainConstants } from '@quec-app-business/main-api';
import { IPolicyRouteParams, PolicySource, PolicyType, PrivacyPolicyConstants } from '@quec-app-business/privacy-policy-api';
import { QuecUserService } from '@quec-app-sdk/user-sdk';

import { QuecLoginButton } from '../components/QuecLoginButton/Index';
import { QuecLoginPolicy } from '../components/QuecLoginPolicy/Index';
import { buildLoginPolicyDialog, ILoginPolicyDialogData } from '../components/QuecLoginPolicyConfirmDialog/Index';
import { QuecUnderlineTextInput } from '../components/QuecUnderlineTextInput/Index';

@HMRouter({ pageUrl: LoginConstants.LOGIN_ROUTE })
@ComponentV2
export struct LoginPage {
  private lifecycleOwner: IHMLifecycleOwner | null = null
  private policyDialog: IQuecDialogHandle<ILoginPolicyDialogData> | null = null
  @Local private windowInsets: WindowInsetsState = getWindowInsetsState()
  @Local private hasAgreedPolicy: boolean = false
  @Local private account: string = ''
  @Local private password: string = ''
  private onPageBackPressed = (): boolean => {
    this.moveAppToBackground()
    return true
  }

  aboutToAppear(): void {
    this.lifecycleOwner = HMRouterMgr.getCurrentLifecycleOwner()
    this.lifecycleOwner?.addObserver(HMLifecycleState.onBackPressed, this.onPageBackPressed)
  }

  aboutToDisappear(): void {
    this.lifecycleOwner?.removeObserver(HMLifecycleState.onBackPressed, this.onPageBackPressed)
    this.closePolicyDialog()
    this.lifecycleOwner = null
  }

  @Computed
  get loginVerify(): boolean {
    return this.account.length >= 1 && this.password.length >= 6
  }

  private moveAppToBackground(): void {
    const context = this.getUIContext().getHostContext() as common.UIAbilityContext
    context.moveAbilityToBackground().catch()
  }

  private showPolicyDialog(): void {
    if (this.policyDialog !== null) {
      return
    }
    const data: ILoginPolicyDialogData = {
      onCancel: () => this.closePolicyDialog(),
      onConfirm: () => this.confirmPolicyAndLogin(),
      onOpenPolicy: (type: PolicyType, title: ResourceStr) => {
        this.openPolicy(type, title)
      }
    }
    const dialog = QuecDialog.showBottom(
      this,
      wrapBuilder(buildLoginPolicyDialog),
      data,
      {
        width: '100%',
        cornerRadius: {
          topLeft: 20,
          topRight: 20,
          bottomLeft: 0,
          bottomRight: 0
        },
        closeOnMask: true,
        closeOnBack: true,
        onClosed: () => {
          this.policyDialog = null
        }
      }
    )
    this.policyDialog = dialog
    dialog.ready.catch((error: Error) => {
      console.error(`Open login policy dialog failed: ${error.message}`)
    })
  }

  private async closePolicyDialog(): Promise<void> {
    await this.policyDialog?.close()
  }

  private async confirmPolicyAndLogin(): Promise<void> {
    this.hasAgreedPolicy = true
    try {
      await this.closePolicyDialog()
    } catch (error) {
      QuecToast.show(this, (error as Error).message)
      return
    }
    await this.login()
  }

  private openPolicy(type: PolicyType, title: ResourceStr): void {
    const params: IPolicyRouteParams = { source: PolicySource.LATEST, type, title }
    HMRouterMgr.push({ pageUrl: PrivacyPolicyConstants.PRIVACY_WEBVIEW_ROUTE, param: params })
  }

  private async login(): Promise<void> {
    if (!this.loginVerify) {
      return
    }
    if (!this.hasAgreedPolicy) {
      this.showPolicyDialog()
      return
    }
    try {
      const loading = QuecLoading.show(this)
      try {
        await loading.ready
        const account: string = this.account.trim()
        const userService = QuecUserService.getInstance()
        if (account.includes('@')) {
          await userService.loginByEmail(account, this.password)
        } else {
          await userService.loginByPhone(account, this.password, '86')
        }
      } finally {
        await loading.close().catch((error: Error) => {
          console.error(`[LoginPage] Close loading failed: ${error.message}`)
        })
      }
      HMRouterMgr.replace({ pageUrl: MainConstants.MAIN_ROUTE })
    } catch (error) {
      QuecToast.show(this, (error as Error).message)
    }
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      Column() {
      }
      .width('100%')
      .height(this.windowInsets.top + 180)
      .linearGradient({
        direction: GradientDirection.Bottom,
        colors: [
          [QuecColorUtils.getColorWithAlpha(0.12, $r('app.color.M1')), 0],
          [QuecColorUtils.getColorWithAlpha(0.02, $r('app.color.B1')), 1]
        ]
      })

      Column() {
        QuecTitleBar({
          transparent: true,
          leftIconVisible: false,
          rightText: {
            text: $r('app.string.quec_login_register'),
            color: $r('app.color.W2'),
            onClick: () => {
            },
          }
        })

        Column() {
          Text($r('app.string.quec_password_login'))
            .fontColor($r('app.color.W1'))
            .fontSize(24)
            .fontWeight(FontWeight.Medium)
          Column({ space: 45 }) {
            QuecUnderlineTextInput({
              value: this.account,
              placeholder: $r('app.string.quec_login_account'),
              onValueChange: (val) => {
                this.account = val
              }
            })
            QuecUnderlineTextInput({
              inputType: InputType.Password,
              value: this.password,
              placeholder: $r('app.string.quec_login_psd'),
              onValueChange: (val) => {
                this.password = val
              }
            })
          }.margin({ top: 52 })

          Text($r('app.string.quec_login_forget'))
            .width('100%')
            .textAlign(TextAlign.RIGHT)
            .fontSize(14)
            .fontColor($r('app.color.W2'))
            .margin({ top: 5 })
            .onClick(() => {
              console.log('ready to navigate forget page')
            })

          QuecLoginPolicy({
            checked: this.hasAgreedPolicy,
            onChecked: (checked) => {
              this.hasAgreedPolicy = checked
            },
            onOpenPolicy: (type: PolicyType, title: ResourceStr) => {
              this.openPolicy(type, title)
            }
          })
            .margin({ top: 16 })

          QuecLoginButton({
            text: $r('app.string.quec_login'),
            verify: this.loginVerify,
            onLogin: () => this.login()
          })

          Text($r('app.string.quec_login_code'))
            .width('100%')
            .textAlign(TextAlign.Center)
            .fontSize(14)
            .fontColor($r('app.color.W2'))
            .margin({ top: 24 })
        }
        .padding({ top: 12, left: 28, right: 28 })
        .alignItems(HorizontalAlign.Start)

      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.B2'))
  }
}
