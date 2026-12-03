import { QuecOemConfigManager } from '@quec/oem-app-config'

export class QuecApiUrl {
  public static paas(path: string): string {
    return QuecApiUrl.join(QuecOemConfigManager.current.network.baseUrl, path, 'baseUrl')
  }

  public static saas(path: string): string {
    return QuecApiUrl.join(QuecOemConfigManager.current.network.saasUrl, path, 'saasUrl')
  }

  private static join(host: string, path: string, field: string): string {
    if (host.length === 0) {
      throw new Error(`OEM configuration for the selected region is missing network.${field}`)
    }
    return host.replace(/\/+$/, '') + '/' + path.replace(/^\/+/, '')
  }
}
