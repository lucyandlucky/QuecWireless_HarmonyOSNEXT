export class PrivacyPolicyConstants {
  public static readonly PRIVACY_WEBVIEW_ROUTE: string = 'QuecPrivacyWebViewPage'
}

export enum PolicySource {
  LATEST,
  DIRECT_URL
}

export enum PolicyType {
  PRIVACY = 'PRIVACY',
  SERVICE = 'SERVICE'
}

export interface IPolicyRouteParams {
  source: PolicySource,
  type?: PolicyType
  url?: string
  title: ResourceStr
  downloadUrl?: string
}
