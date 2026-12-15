import { InternalAxiosRequestConfig } from '@ohos/axios'
import { QuecMmkvManager } from '@quec-app-basic/mmkv'
import { QuecTokenManager } from '@quec-app-sdk/common-tools'
import { IQuecRequestInterceptor } from './QuecRequestInterceptor'

export class QuecRequestTokenInterceptor implements IQuecRequestInterceptor {
  public handler(config: InternalAxiosRequestConfig): InternalAxiosRequestConfig {
    if (config.headers.has('Authorization') || !QuecMmkvManager.isInitialized()) {
      return config
    }
    const token: string = QuecTokenManager.getAccessToken()
    if (token.trim().length > 0) {
      config.headers.set('Authorization', token)
    }
    return config
  }
}
