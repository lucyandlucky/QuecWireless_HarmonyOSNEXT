import { common } from '@kit.AbilityKit'
import { url, util } from '@kit.ArkTS'
import { QLog } from '@quec-app-basic/log'
import { parse } from 'yaml'

import { IQuecOemAppConfig, IQuecOemNetworkConfig } from '../model/QuecOemAppConfig'
import { QuecOemNetworkConfigModel } from '../model/QuecOemNetworkConfigModel'
import { QuecRegion } from '../model/QuecRegion'
import { QuecOemAppTabConfigParser } from '../parser/QuecOemAppTabConfigParser'
import { QuecOemBasicConfigParser } from '../parser/QuecOemBasicConfigParser'
import { QuecOemBusinessConfigParser } from '../parser/QuecOemBusinessConfigParser'
import { QuecOemNetworkConfigParser } from '../parser/QuecOemNetworkConfigParser'
import { QuecOemRawReader as R, QuecRawObject, QuecRawValue } from '../parser/QuecOemRawReader'
import { QuecUserCenterConfigParser } from '../parser/QuecUserCenterConfigParser'

const TAG: string = 'QuecOemConfigManager'
const APP_CONFIG_PATH: string = 'config/app_config.yml'
const DEFAULT_CONFIG_ID: number = 111

export class QuecOemConfigManager {
  private static config?: IQuecOemAppConfig

  private static readSource(context: common.Context): string {
    try {
      const bytes: Uint8Array = context.resourceManager.getRawFileContentSync(APP_CONFIG_PATH)
      return util.TextDecoder.create('utf-8').decodeToString(bytes)
    } catch (_) {
      throw new Error(`Failed to read OEM configuration ${APP_CONFIG_PATH}`)
    }
  }

  public static get current(): IQuecOemAppConfig {
    const config = QuecOemConfigManager.config
    if (config === undefined) {
      throw new Error('OEM configuration has not been initialized')
    }
    return config
  }

  public static init(context: common.Context, savedRegion: number = QuecRegion.CHINA): IQuecOemAppConfig {
    const source = QuecOemConfigManager.readSource(context)
    const config = parseOemAppConfig(source, savedRegion)

    if (config.appTab.tabs.length === 0) {
      QLog.e(TAG, 'No bottom tabs configured in appTabBarConfig or business.appTab')
    }
    QuecOemConfigManager.config = config
    QLog.i(TAG, `OEM configuration loaded for ${networkKey(config.region)}`)
    return config
  }

  public static resolveRegion(area: string, savedRegion: number): QuecRegion {
    if (area === 'china') return QuecRegion.CHINA
    if (savedRegion === QuecRegion.NORTH_AMERICA) return QuecRegion.NORTH_AMERICA
    if (savedRegion === QuecRegion.EUROPE) return QuecRegion.EUROPE
    return area === 'europe' ? QuecRegion.EUROPE : QuecRegion.NORTH_AMERICA
  }

  public static getNetwork(network: IQuecOemNetworkConfig, region: QuecRegion): QuecOemNetworkConfigModel {
    switch (region) {
      case QuecRegion.EUROPE:
        return network.europe
      case QuecRegion.NORTH_AMERICA:
        return network.northAmerica
      default:
        return network.china
    }
  }
}

/** 构建生效配置。资源读取、区服保存和发布由 init 负责。 */
export function parseOemAppConfig(source: string, savedRegion: number): IQuecOemAppConfig {
  let parsed: QuecRawValue
  try {
    parsed = parse(source) as QuecRawValue
  } catch (_) {
    throw new Error(`Invalid YAML in OEM configuration ${APP_CONFIG_PATH}`)
  }
  const raw = R.asObject(parsed)
  if (raw === undefined) {
    throw new Error('OEM configuration must be a YAML mapping')
  }

  const basic = QuecOemBasicConfigParser.parse(R.object(raw, 'basic'))
  const region = QuecOemConfigManager.resolveRegion(basic.area, savedRegion)
  const network = parseNetworkConfig(R.object(raw, 'network'))
  const regionKey = networkKey(region)
  validateNetwork(QuecOemConfigManager.getNetwork(network, region), regionKey)

  const business = QuecOemBusinessConfigParser.parse(R.object(raw, 'business'))
  const config: IQuecOemAppConfig = {
    configId: R.number(raw, 'configId', DEFAULT_CONFIG_ID),
    appVersion: basic.appVersion,
    basic: basic,
    region: region,
    network: network,
    appTab: QuecOemAppTabConfigParser.parse(R.objectArray(raw, 'appTabBarConfig'), business.appTab),
    userCenter: QuecUserCenterConfigParser.parse(business, basic)
  }
  return config
}

function networkKey(region: QuecRegion): string {
  switch (region) {
    case QuecRegion.EUROPE:
      return 'europe'
    case QuecRegion.NORTH_AMERICA:
      return 'northAmerica'
    default:
      return 'china'
  }
}

function parseNetworkConfig(raw: QuecRawObject | undefined): IQuecOemNetworkConfig {
  return {
    china: QuecOemNetworkConfigParser.parseRegion(R.object(raw, 'china')),
    europe: QuecOemNetworkConfigParser.parseRegion(R.object(raw, 'europe')),
    northAmerica: QuecOemNetworkConfigParser.parseRegion(R.object(raw, 'northAmerica'))
  }
}

function validateNetwork(network: QuecOemNetworkConfigModel, regionKey: string): void {
  const fieldPath = `network.${regionKey}`
  const baseUrl = network.baseUrl
  const invalidBaseUrl = `${fieldPath}.baseUrl must be a valid HTTP(S) URL`
  let address: url.URL
  try {
    address = url.URL.parseURL(baseUrl)
  } catch (_) {
    throw new Error(invalidBaseUrl)
  }
  if (!/^https?:\/\//i.test(baseUrl) || address.hostname.length === 0) {
    throw new Error(invalidBaseUrl)
  }
  if (network.userDomain.trim().length === 0) {
    throw new Error(`${fieldPath}.userDomain must not be empty`)
  }
  if (network.userDomainSecret.trim().length === 0) {
    throw new Error(`${fieldPath}.userDomainSecret must not be empty`)
  }
}
