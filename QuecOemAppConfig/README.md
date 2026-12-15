# @quec-app-basic/oem-app-config

The HarmonyOS app reads the Android OEM YAML format from `entry/src/main/resources/rawfile/config/app_config.yml`. The module provides the selected region's network settings, request metadata, bottom tabs, and personal center menus.

## Startup

Initialize MMKV and logging before loading the OEM configuration. Use the returned configuration to initialize the network and user SDKs.

```typescript
QuecMmkvManager.init(applicationContext)
QLog.init(applicationContext)
const config = QuecOemConfigManager.init(applicationContext)
setupNetwork(config.configId, config.appVersion)
setupUserSdk(config.network)
```

## Reading the configuration

```typescript
const config = QuecOemConfigManager.current
config.region
config.network.baseUrl
config.appTab.tabs
config.userCenter.other
```

After startup, `current` returns the same `IQuecOemAppConfig` instance as `init()`. Business modules treat it as configuration data. `QuecApiUrl` uses the selected region to build PaaS and SaaS request URLs. The main page matches built-in tab pages by `title`, as Android does.

## Parsers

The basic and business parsers read the fields needed for startup and UI configuration. The network parser builds the selected region's model. The Tab parser prefers `appTabBarConfig` and falls back to the JSON in `business.appTab`. It normalizes the legacy scene title `quec_tab2_title` to `quec_tab2_title_scene`. The personal center parser derives menus from the basic and business models.

## Region selection

Region selection uses `basic.area` in YAML and `service_type` in MMKV.

1. China packages use `CHINA`.
2. Overseas packages use a saved `EUROPE` or `NORTH_AMERICA` preference when available.
3. For an overseas package without a saved preference, `europe` selects `EUROPE` and other areas select `NORTH_AMERICA`.

## Validation

- Startup requires a readable YAML mapping. The selected region must have a valid HTTP(S) `baseUrl`, a `userDomain`, and a `userDomainSecret`. Load errors propagate to the application startup callback, which records the error before the SDKs initialize.
- Once validation succeeds, `init()` saves the region to MMKV and publishes the configuration. A failed MMKV write is logged and the app uses the selected region for the current run.
- `basic.appVersion` supplies the request header. Optional fields use their parser defaults, such as `111` for a missing `configId` and an empty list for missing tabs. `saasUrl` is optional at startup and required when calling `QuecApiUrl.saas()`.

## Personal center

The parsed business fields are `appTab`, `userCenterConfig`, `isHomeList`, `isShowDeviceManager`, `isShowMessageCenter`, `isShowFeedback`, and `quecFeedbackPanel`. Other business fields still hold their model defaults.

`QuecUserCenterConfigParser` reads the header, function, and other groups from `business.userCenterConfig`. Function items require their corresponding business switches; device management also requires `basic.appTypeId === 1166110884101666 || !business.isHomeList`. Feedback uses `quecFeedbackPanel` when it is positive. Disabled or unsupported items are removed from `configs`, group order within `configs` is retained, and empty menu groups become `null`. The individual fields such as `device` and `feedback` refer to the same objects as the filtered groups.

Missing or invalid user-center JSON produces an empty model without adding hardcoded menus. Invalid JSON is logged without printing the configuration contents. Banner, selected services, third-party voice, medals, and their switches are not parsed yet.

## Not parsed yet

The remaining business fields and `QuecOemThirdPlatformConfigModel` are not parsed. `QuecThirdVoiceConfig` will also require deriving configuration from `business.alexaConfig` and `business.googleAssistantConfig`.

Also not ported: the utility classes (`QuecOemConfigUtil`, `QuecDarkModeUtil`, `QuecUserCenterConfigUtil`), `isHaveSmart`, and decryption of the encrypted configuration format, where Android decrypts files starting with `Base64("quectel")` using AES/ECB/PKCS7. Port these from the Android sources when they are needed.
