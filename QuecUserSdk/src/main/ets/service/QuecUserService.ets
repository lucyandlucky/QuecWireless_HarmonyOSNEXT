import { QuecMmkvManager } from '@quec/mmkv'
import { QuecTokenManager } from '@quec/common-tools'
import { QuecFormBody, IQuecPaaSResponse } from '@quec/network-v2'
import { JSON } from '@kit.ArkTS'

import { QuecUserSdkConfig } from '../config/QuecUserSdkConfig'
import { QuecUserConstants } from '../constants/QuecUserConstants'
import { IQuecLoginTokenData, IQuecUserModel } from '../model/QuecUserModel'
import { QuecLoginRequestBuilder } from './QuecLoginRequestBuilder'
import { QuecUserApi, IQuecUserDataSource } from './QuecUserApi'

export class QuecUserService {
  private static instance: QuecUserService | undefined
  private readonly loginBuilder: QuecLoginRequestBuilder
  private readonly dataSource: IQuecUserDataSource
  private currentUser: IQuecUserModel | undefined

  private constructor(config?: QuecUserSdkConfig) {
    this.loginBuilder = new QuecLoginRequestBuilder(config)
    this.dataSource = new QuecUserApi()
  }

  private static getInstance(): QuecUserService {
    const instance: QuecUserService | undefined = QuecUserService.instance
    if (instance === undefined) {
      throw new Error('QuecUserService.initialize() must be called before use')
    }
    return instance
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

  private async fetchUserInfo(): Promise<IQuecUserModel> {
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

  private async finishLogin(data: IQuecLoginTokenData): Promise<void> {
    this.saveToken(data)
    this.currentUser = undefined
    await this.fetchUserInfo()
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

  public static async logout(): Promise<void> {
    const service: QuecUserService = QuecUserService.getInstance()
    await service.dataSource.logout()
    service.clearLoginInfo()
  }

  public static init(config?: QuecUserSdkConfig): void {
    QuecUserService.instance = new QuecUserService(config)
  }

  public static isLogin(): boolean {
    return QuecTokenManager.isLogin()
  }

  public static getToken(): string {
    return QuecTokenManager.getAccessToken()
  }

  public static async loginByEmail(email: string, password: string): Promise<void> {
    const service: QuecUserService = QuecUserService.getInstance()
    const formBody: QuecFormBody =
      service.loginBuilder.buildEmailPasswordLogin(email, password)
    const response: IQuecPaaSResponse<IQuecLoginTokenData> = await service.dataSource.loginByEmail(formBody)
    const tokenData: IQuecLoginTokenData | null | undefined = response.data
    if (tokenData === null || tokenData === undefined) {
      throw new Error('Response data is empty')
    }
    await service.finishLogin(tokenData)
  }

  public static async loginByPhone(
    phone: string,
    password: string,
    internationalCode?: string
  ): Promise<void> {
    const service: QuecUserService = QuecUserService.getInstance()
    const formBody: QuecFormBody = service.loginBuilder.buildPhonePasswordLogin(
      phone,
      password,
      internationalCode
    )
    const response: IQuecPaaSResponse<IQuecLoginTokenData> = await service.dataSource.loginByPhone(formBody)
    const tokenData: IQuecLoginTokenData | null | undefined = response.data
    if (tokenData === null || tokenData === undefined) {
      throw new Error('Response data is empty')
    }
    await service.finishLogin(tokenData)
  }

  public static getUserModel(): IQuecUserModel | undefined {
    const service = QuecUserService.getInstance()

    if (service.currentUser !== undefined) {
      return service.currentUser
    }
    return service.loadCachedUser()
  }

  public static getUserInfo(): Promise<IQuecUserModel> {
    return QuecUserService.getInstance().fetchUserInfo()
  }
}
