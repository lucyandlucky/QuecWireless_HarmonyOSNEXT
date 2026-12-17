/**
 * App 网络配置信息
 */
export class QuecOemNetworkConfigModel {
  environment: string = ''
  baseUrl: string = ''
  webSocketUrl: string = ''
  webSocketV2Url: string = ''
  saasUrl: string = ''
  userDomain: string = ''
  userDomainSecret: string = ''

  ssid: string = ''
  resetPswStid: string = ''
  loginStid: string = ''
  registerStid: string = ''
  cancelStid: string = ''

  eaid: string = ''
  resetPswEtid: string = ''
  registerEtid: string = ''
  cancelEtid: string = ''
  bootstrapUrl: string = ''
  bootstrapPath: string = ''
  bootstrapToken: string = ''
}
