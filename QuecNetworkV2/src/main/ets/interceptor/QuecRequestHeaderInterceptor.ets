import { InternalAxiosRequestConfig } from '@ohos/axios'
import { GlobalConfig } from '@quec-app-sdk/common-tools'

import { IQuecAxiosRequestConfig } from '../model/QuecRequestConfig'
import { IQuecRequestInterceptor } from './QuecRequestInterceptor'

export class QuecRequestHeaderInterceptor implements IQuecRequestInterceptor {
  public handler(config: InternalAxiosRequestConfig): InternalAxiosRequestConfig {
    const headers = config.headers
    if (!headers.has('appId')) {
      headers.set('appId', GlobalConfig.getAppId())
    }
    if (!headers.has('appVersion')) {
      headers.set('appVersion', GlobalConfig.getAppVersion())
    }
    if (!headers.has('appSystemType')) {
      headers.set('appSystemType', 'harmony')
    }
    if ((config as IQuecAxiosRequestConfig).quecFormBody) {
      headers.setContentType('application/x-www-form-urlencoded')
    } else if (!headers.has('Content-Type')) {
      headers.set('Content-Type', 'application/json')
    }
    if (!headers.has('X-Q-language')) {
      headers.set('X-Q-language', 'zh_CN')
    }
    return config
  }
}
