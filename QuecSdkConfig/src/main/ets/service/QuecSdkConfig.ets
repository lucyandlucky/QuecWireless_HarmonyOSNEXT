import { url } from '@kit.ArkTS'
import { IQuecSdkConfig } from '../model/IQuecSdkConfig'

export class QuecSdkConfig {
  private static instance: QuecSdkConfig | undefined
  private config: IQuecSdkConfig | undefined

  private constructor() {
  }

  public static getInstance(): QuecSdkConfig {
    if (QuecSdkConfig.instance === undefined) {
      QuecSdkConfig.instance = new QuecSdkConfig()
    }
    return QuecSdkConfig.instance
  }

  public init(config: IQuecSdkConfig): void {
    const appId = config.appId.trim()
    const baseUrl = config.baseUrl.trim()
    if (appId.length === 0) {
      throw new Error('SDK configuration requires appId')
    }
    QuecSdkConfig.validateUrl(baseUrl, 'baseUrl', true)
    if (config.userDomain.trim().length === 0) {
      throw new Error('SDK configuration requires userDomain')
    }
    if (config.userDomainSecret.trim().length === 0) {
      throw new Error('SDK configuration requires userDomainSecret')
    }

    const normalized: IQuecSdkConfig = {
      appId,
      appVersion: config.appVersion,
      baseUrl,
      saasUrl: config.saasUrl.trim(),
      webSocketUrl: config.webSocketUrl,
      webSocketV2Url: config.webSocketV2Url,
      bootstrapUrl: config.bootstrapUrl,
      bootstrapPath: config.bootstrapPath,
      bootstrapToken: config.bootstrapToken,
      userDomain: config.userDomain.trim(),
      userDomainSecret: config.userDomainSecret,
      ssid: config.ssid,
      resetPswStid: config.resetPswStid,
      loginStid: config.loginStid,
      registerStid: config.registerStid,
      cancelStid: config.cancelStid,
      eaid: config.eaid,
      resetPswEtid: config.resetPswEtid,
      registerEtid: config.registerEtid,
      cancelEtid: config.cancelEtid
    }
    const instance = QuecSdkConfig.getInstance()
    instance.config = normalized
  }

  public get current(): IQuecSdkConfig {
    const config = this.config
    if (config === undefined) {
      throw new Error('QuecSdkConfig.init must be called before use')
    }
    return config
  }

  private static validateUrl(value: string, field: string, required: boolean): void {
    if (value.length === 0) {
      if (required) {
        throw new Error(`SDK configuration requires ${field}`)
      }
      return
    }
    let address: url.URL
    try {
      address = url.URL.parseURL(value)
    } catch (_) {
      throw new Error(`SDK configuration ${field} must be a valid URL`)
    }
    if (!/^https?:\/\//i.test(value) || address.hostname.length === 0) {
      throw new Error(`SDK configuration ${field} must be a valid HTTP(S) URL`)
    }
  }
}
