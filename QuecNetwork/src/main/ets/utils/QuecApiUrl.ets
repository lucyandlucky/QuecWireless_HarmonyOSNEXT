import { GlobalConfig } from '@quec-app-sdk/common-tools'

export class QuecApiUrl {
  private static join(host: string, path: string, field: string): string {
    if (host.length === 0) {
      throw new Error(`OEM configuration for the selected region is missing network.${field}`)
    }
    return host.replace(/\/+$/, '') + '/' + path.replace(/^\/+/, '')
  }

  public static paas(path: string): string {
    return QuecApiUrl.join(GlobalConfig.getBaseUrl(), path, 'baseUrl')
  }

  public static saas(path: string): string {
    return QuecApiUrl.join(GlobalConfig.getSaasUrl(), path, 'saasUrl')
  }
}
