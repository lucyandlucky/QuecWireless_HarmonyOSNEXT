import { common } from '@kit.AbilityKit'
import { QuecMmkvManager } from '@quec-app-basic/mmkv'
import { QuecCommonConstants } from '../constants/QuecCommonConstants'

export class QuecCommonManager {
  private static instance: QuecCommonManager | undefined
  private storage: QuecMmkvManager | undefined

  private constructor() {
  }

  private getStorage(): QuecMmkvManager {
    const storage = this.storage
    if (storage === undefined) {
      throw new Error('QuecCommonManager.init must be called before use')
    }
    return storage
  }

  public static getInstance(): QuecCommonManager {
    if (QuecCommonManager.instance === undefined) {
      QuecCommonManager.instance = new QuecCommonManager()
    }
    return QuecCommonManager.instance
  }

  public init(context: common.ApplicationContext): void {
    if (this.storage !== undefined) {
      return
    }
    QuecMmkvManager.init(context)
    this.storage = QuecMmkvManager.getInstance(QuecCommonConstants.STORAGE_SCOPE)
  }

  public configServiceType(serviceType: number): boolean {
    return this.getStorage().putInt(QuecCommonConstants.SERVICE_TYPE, serviceType)
  }

  public getServiceType(defaultValue: number = 0): number {
    const storage = this.getStorage()
    if (storage.contains(QuecCommonConstants.SERVICE_TYPE)) {
      return storage.getInt(QuecCommonConstants.SERVICE_TYPE, defaultValue)
    }
    const legacyStorage = QuecMmkvManager.getInstance()
    const legacyServiceType = legacyStorage.getInt(QuecCommonConstants.SERVICE_TYPE, defaultValue)
    storage.putInt(QuecCommonConstants.SERVICE_TYPE, legacyServiceType)
    return legacyServiceType
  }

  public configUserDomain(userDomain: string): boolean {
    return this.getStorage().putString(QuecCommonConstants.USER_DOMAIN, userDomain)
  }

  public getUserDomain(): string {
    return this.getStorage().getString(QuecCommonConstants.USER_DOMAIN)
  }

  public configDomainSecret(secret: string): boolean {
    return this.getStorage().putString(QuecCommonConstants.DOMAIN_SECRET, secret)
  }

  public getDomainSecret(): string {
    return this.getStorage().getString(QuecCommonConstants.DOMAIN_SECRET)
  }
}
