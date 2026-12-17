export interface IQuecSdkConfig {
  readonly appId: string
  readonly appVersion: string
  readonly baseUrl: string
  readonly saasUrl: string
  readonly webSocketUrl: string
  readonly webSocketV2Url: string
  readonly bootstrapUrl: string
  readonly bootstrapPath: string
  readonly bootstrapToken: string
  readonly userDomain: string
  readonly userDomainSecret: string
  readonly ssid: string
  readonly resetPswStid: string
  readonly loginStid: string
  readonly registerStid: string
  readonly cancelStid: string
  readonly eaid: string
  readonly resetPswEtid: string
  readonly registerEtid: string
  readonly cancelEtid: string
}
