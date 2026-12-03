import { AxiosHeaders, QuecNetworkV2 } from '@quec/network-v2'

const APP_SYSTEM_TYPE: string = 'harmony'

/** 公共请求头走 Axios defaults，各接口使用 QuecApiUrl 生成完整地址。 */
export function setupNetwork(configId: number, appVersion: string): void {
  const headers: AxiosHeaders = new AxiosHeaders()
  headers.set('appId', configId.toString())
  headers.set('appVersion', appVersion)
  headers.set('appSystemType', APP_SYSTEM_TYPE)
  QuecNetworkV2.init({ headers: headers })
}
