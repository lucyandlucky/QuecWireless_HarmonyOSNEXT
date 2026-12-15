import { QuecSdkConfig } from '@quec/sdk-config'

export class GlobalConfig {
  public static getAppId(): string {
    return QuecSdkConfig.getInstance().current.appId
  }

  public static getAppVersion(): string {
    return QuecSdkConfig.getInstance().current.appVersion
  }

  public static getBaseUrl(): string {
    return QuecSdkConfig.getInstance().current.baseUrl
  }

  public static getSaasUrl(): string {
    return QuecSdkConfig.getInstance().current.saasUrl
  }

  public static getWebSocketUrl(): string {
    return QuecSdkConfig.getInstance().current.webSocketUrl
  }

  public static getWebSocketV2Url(): string {
    return QuecSdkConfig.getInstance().current.webSocketV2Url
  }

  public static getBootstrapUrl(): string {
    return QuecSdkConfig.getInstance().current.bootstrapUrl
  }

  public static getBootstrapPath(): string {
    return QuecSdkConfig.getInstance().current.bootstrapPath
  }

  public static getBootstrapToken(): string {
    return QuecSdkConfig.getInstance().current.bootstrapToken
  }

  public static getUserDomain(): string {
    return QuecSdkConfig.getInstance().current.userDomain
  }

  public static getUserDomainSecret(): string {
    return QuecSdkConfig.getInstance().current.userDomainSecret
  }

  public static getSsid(): string {
    return QuecSdkConfig.getInstance().current.ssid
  }

  public static getLoginStid(): string {
    return QuecSdkConfig.getInstance().current.loginStid
  }

  public static getRegisterStid(): string {
    return QuecSdkConfig.getInstance().current.registerStid
  }

  public static getResetPswStid(): string {
    return QuecSdkConfig.getInstance().current.resetPswStid
  }

  public static getCancelStid(): string {
    return QuecSdkConfig.getInstance().current.cancelStid
  }

  public static getEaid(): string {
    return QuecSdkConfig.getInstance().current.eaid
  }

  public static getRegisterEtid(): string {
    return QuecSdkConfig.getInstance().current.registerEtid
  }

  public static getResetPswEtid(): string {
    return QuecSdkConfig.getInstance().current.resetPswEtid
  }

  public static getCancelEtid(): string {
    return QuecSdkConfig.getInstance().current.cancelEtid
  }

  public static getBaseUserUrl(): string {
    return GlobalConfig.getBaseUrl() + '/v2/enduser'
  }

  public static getBaseBindingUrl(): string {
    return GlobalConfig.getBaseUrl() + '/v2/binding'
  }

  public static getBaseDeviceGroupUrl(): string {
    return GlobalConfig.getBaseUrl() + '/v2/devicegroup'
  }

  public static getBaseContentAgreementUrl(): string {
    return GlobalConfig.getBaseUrl() + '/v2/contentagreement'
  }
}
