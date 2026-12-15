import { JSON } from '@kit.ArkTS'
import { GlobalConfig, QuecTokenManager } from '@quec-app-sdk/common-tools'
import { QuecDigestUtils } from '@quec-app-basic/encrypt'
import { QuecMmkvManager } from '@quec-app-basic/mmkv'
import { IQuecPaaSResponse, QuecFormBody } from '@quec-app-sdk/network-v2'

import { QuecUserConstants } from '../constants/QuecUserConstants'
import { IQuecLoginTokenData, IQuecUserModel } from '../model/QuecUserModel'
import { QuecEncryptedPassword, QuecPasswordEncryptor } from './QuecPasswordEncryptor'
import { IQuecUserDataSource, QuecUserApi } from './QuecUserApi'

export class QuecUserService {
  private static instance: QuecUserService | undefined
  private readonly dataSource: IQuecUserDataSource
  private currentUser: IQuecUserModel | undefined

  private constructor() {
    this.dataSource = new QuecUserApi()
  }

  private createPasswordLoginForm(
    type: 'email' | 'phone',
    account: string,
    password: string,
    internationalCode: string = ''
  ): QuecFormBody {
    const encrypted: QuecEncryptedPassword = QuecPasswordEncryptor.encrypt(password)
    const userDomainSecret: string = GlobalConfig.getUserDomainSecret()
    const signatureSource: string =
      internationalCode + account + encrypted.encryptedPassword + encrypted.random + userDomainSecret
    const signature: string = QuecDigestUtils.sha256(signatureSource)
    if (signature.length === 0) {
      throw new Error('Failed to generate ' + type + ' login signature')
    }

    const formBody: QuecFormBody = {}
    if (internationalCode.length > 0) {
      formBody['internationalCode'] = internationalCode
    }
    formBody[type] = account
    formBody['pwd'] = encrypted.encryptedPassword
    formBody['random'] = encrypted.random
    formBody['userDomain'] = GlobalConfig.getUserDomain()
    formBody['signature'] = signature
    return formBody
  }

  private saveToken(data: IQuecLoginTokenData): void {
    const saved: boolean = QuecTokenManager.saveToken(
      data.accessToken.token,
      data.refreshToken.token,
      data.accessToken.expirationTime,
      data.refreshToken.expirationTime
    )
    if (!saved) {
      throw new Error('Failed to save login token')
    }
  }

  private async finishLogin(data: IQuecLoginTokenData): Promise<void> {
    this.saveToken(data)
    this.currentUser = undefined
    await this.getUserInfo()
  }

  private loadCachedUser(): IQuecUserModel | undefined {
    const cached: string = QuecMmkvManager
      .getInstance()
      .getString(QuecUserConstants.KEY_USER_MODEL)

    if (cached.length === 0) {
      return undefined
    }

    try {
      const parsed: Object | null = JSON.parse(cached)
      if (parsed === null) {
        return undefined
      }
      const user: IQuecUserModel = parsed as IQuecUserModel
      this.currentUser = user
      return user
    } catch (error) {
      QuecMmkvManager
        .getInstance()
        .remove(QuecUserConstants.KEY_USER_MODEL)
      return undefined
    }
  }

  private clearLoginInfo(): void {
    QuecTokenManager.clearToken()
    QuecMmkvManager.getInstance()
      .removeValues([
        QuecUserConstants.KEY_USER_UID,
        QuecUserConstants.KEY_USER_MODEL
      ])
    this.currentUser = undefined
  }

  public static getInstance(): QuecUserService {
    if (QuecUserService.instance === undefined) {
      QuecUserService.instance = new QuecUserService()
    }
    return QuecUserService.instance
  }

  public async logout(): Promise<void> {
    await this.dataSource.logout()
    this.clearLoginInfo()
  }

  public isLogin(): boolean {
    return QuecTokenManager.isLogin()
  }

  public getToken(): string {
    return QuecTokenManager.getAccessToken()
  }

  public async loginByEmail(email: string, password: string): Promise<void> {
    if (email.trim().length === 0) {
      throw new Error('Email must not be empty')
    }
    const formBody: QuecFormBody = this.createPasswordLoginForm('email', email, password)
    const response: IQuecPaaSResponse<IQuecLoginTokenData> = await this.dataSource.loginByEmail(formBody)
    const tokenData: IQuecLoginTokenData | null | undefined = response.data
    if (tokenData === null || tokenData === undefined) {
      throw new Error('Response data is empty')
    }
    await this.finishLogin(tokenData)
  }

  public async loginByPhone(
    phone: string,
    password: string,
    internationalCode?: string
  ): Promise<void> {
    if (phone.trim().length === 0) {
      throw new Error('Phone must not be empty')
    }
    const normalizedCode: string = internationalCode?.split('+').join('') ?? ''
    const formBody: QuecFormBody = this.createPasswordLoginForm('phone', phone, password, normalizedCode)
    const response: IQuecPaaSResponse<IQuecLoginTokenData> = await this.dataSource.loginByPhone(formBody)
    const tokenData: IQuecLoginTokenData | null | undefined = response.data
    if (tokenData === null || tokenData === undefined) {
      throw new Error('Response data is empty')
    }
    await this.finishLogin(tokenData)
  }

  public getUserModel(): IQuecUserModel | undefined {
    if (this.currentUser !== undefined) {
      return this.currentUser
    }
    return this.loadCachedUser()
  }

  public async getUserInfo(): Promise<IQuecUserModel> {
    const response: IQuecPaaSResponse<IQuecUserModel> = await this.dataSource.getUserInfo()
    const user: IQuecUserModel | null | undefined = response.data
    if (user === null || user === undefined) {
      throw new Error('Response data is empty')
    }
    const uidSaved: boolean = QuecMmkvManager
      .getInstance()
      .putString(
        QuecUserConstants.KEY_USER_UID,
        user.uid ?? ''
      )
    const modelSaved: boolean = QuecMmkvManager
      .getInstance()
      .putString(
        QuecUserConstants.KEY_USER_MODEL,
        JSON.stringify(user)
      )
    if (!uidSaved || !modelSaved) {
      throw new Error('Failed to save user information')
    }
    this.currentUser = user
    return user
  }
}
