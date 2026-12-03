import { QuecOemConfigManager } from '@quec/oem-app-config'

export class QuecApiUrl {
  public static paas(path: string): string {
    return QuecApiUrl.join(QuecOemConfigManager.current.network.baseUrl, path)
  }

  public static saas(path: string): string {
    const host = QuecOemConfigManager.current.network.saasUrl.trim()
    if (host.length === 0) {
      throw new Error('OEM configuration for the selected region is missing network.saasUrl')
    }
    return QuecApiUrl.join(host, path)
  }

  private static join(host: string, path: string): string {
    return host.replace(/\/+$/, '') + '/' + path.replace(/^\/+/, '')
  }
}
