import { describe, expect, it } from '@ohos/hypium'
import { QuecRegion } from '../main/ets/model/QuecRegion'
import { parseOemAppConfig } from '../main/ets/service/QuecOemConfigManager'

const CONFIG_YAML: string = [
  "configId: '271'",
  'basic:',
  '  appVersion: 3.0.0',
  '  area: china',
  'network:',
  '  china:',
  "    baseUrl: ' https://cn.example.com/ '",
  '    userDomain: C.DM.1',
  "    userDomainSecret: ' test-secret '",
  '  europe:',
  '    baseUrl: https://eu.example.com',
  "    saasUrl: ' https://saas.example.com/ '",
  '    userDomain: E.SP.1',
  '    userDomainSecret: test-secret',
  '  northAmerica:',
  '    baseUrl: https://us.example.com',
  '    userDomain: U.SP.1',
  '    userDomainSecret: test-secret'
].join('\n')

function parseError(source: string, savedRegion: number = QuecRegion.CHINA): string {
  try {
    parseOemAppConfig(source, savedRegion)
  } catch (error) {
    return (error as Error).message
  }
  return ''
}

export default function quecOemConfigManagerTest(): void {
  describe('QuecOemConfigManager', () => {
    it('converts OEM values and selects China for a China package', 0, () => {
      const config = parseOemAppConfig(CONFIG_YAML, QuecRegion.NORTH_AMERICA)
      expect(config.configId).assertEqual(271)
      expect(config.appVersion).assertEqual('3.0.0')
      expect(config.region).assertEqual(QuecRegion.CHINA)
      expect(config.network.china.baseUrl).assertEqual('https://cn.example.com/')
      expect(config.network.china.userDomain).assertEqual('C.DM.1')
      expect(config.network.china.userDomainSecret).assertEqual(' test-secret ')
      expect(config.network.china.webSocketUrl).assertEqual('')
    })

    it('prefers a saved overseas region', 0, () => {
      const europeYaml = CONFIG_YAML.replace('area: china', 'area: europe')
      const savedNorthAmerica = parseOemAppConfig(europeYaml, QuecRegion.NORTH_AMERICA)
      expect(savedNorthAmerica.region).assertEqual(QuecRegion.NORTH_AMERICA)
      expect(savedNorthAmerica.network.northAmerica.userDomain).assertEqual('U.SP.1')

      const usaYaml = CONFIG_YAML.replace('area: china', 'area: usa')
      const savedEurope = parseOemAppConfig(usaYaml, QuecRegion.EUROPE)
      expect(savedEurope.region).assertEqual(QuecRegion.EUROPE)
      expect(savedEurope.network.europe.userDomain).assertEqual('E.SP.1')
    })

    it('uses the package area when the saved region is unavailable', 0, () => {
      const europe = parseOemAppConfig(CONFIG_YAML.replace('area: china', 'area: europe'), QuecRegion.CHINA)
      expect(europe.region).assertEqual(QuecRegion.EUROPE)
      expect(europe.network.europe.baseUrl).assertEqual('https://eu.example.com')
      expect(europe.network.europe.saasUrl).assertEqual('https://saas.example.com/')

      const northAmerica = parseOemAppConfig(CONFIG_YAML.replace('area: china', 'area: usa'), 99)
      expect(northAmerica.region).assertEqual(QuecRegion.NORTH_AMERICA)
      expect(northAmerica.network.northAmerica.baseUrl).assertEqual('https://us.example.com')
    })

    it('keeps defaults for optional fields', 0, () => {
      const config = parseOemAppConfig(CONFIG_YAML.replace("configId: '271'\n", ''), QuecRegion.CHINA)
      expect(config.configId).assertEqual(111)
      expect(config.network.china.saasUrl).assertEqual('')
      expect(config.appTab.tabs.length).assertEqual(0)
      expect(config.userCenter.other === null).assertTrue()
    })

    it('prefers structured tabs and normalizes the legacy scene title', 0, () => {
      const legacyYaml = [
        CONFIG_YAML,
        'business:',
        '  appTab: >-',
        '    {"tabs":[{"title":"quec_tab2_title"}]}'
      ].join('\n')
      const legacy = parseOemAppConfig(legacyYaml, QuecRegion.CHINA)
      expect(legacy.appTab.tabs[0].title).assertEqual('quec_tab2_title_scene')
      expect(legacy.appTab.tabs[0].tabKey).assertEqual('')

      const structuredYaml = [legacyYaml, 'appTabBarConfig:', '  - tabKey: home_page'].join('\n')
      const structured = parseOemAppConfig(structuredYaml, QuecRegion.CHINA)
      expect(structured.appTab.tabs[0].tabKey).assertEqual('home_page')
    })

    it('reports malformed or non-mapping YAML', 0, () => {
      expect(parseError('network: [')).assertEqual('Invalid YAML in OEM configuration config/app_config.yml')
      expect(parseError('- just\n- a list')).assertEqual('OEM configuration must be a YAML mapping')
    })

    it('validates the selected region and reports the field path', 0, () => {
      const invalidUrlYaml = CONFIG_YAML.replace('baseUrl: https://eu.example.com', 'baseUrl: /relative')
      expect(parseOemAppConfig(invalidUrlYaml, QuecRegion.EUROPE).region).assertEqual(QuecRegion.CHINA)
      expect(parseError(invalidUrlYaml.replace('area: china', 'area: europe')))
        .assertEqual('network.europe.baseUrl must be a valid HTTP(S) URL')

      expect(parseError(CONFIG_YAML.replace('userDomain: C.DM.1', 'userDomain: null')))
        .assertEqual('network.china.userDomain must not be empty')
      expect(parseError(CONFIG_YAML.replace("userDomainSecret: ' test-secret '", 'userDomainSecret: ""')))
        .assertEqual('network.china.userDomainSecret must not be empty')
    })
  })
}
