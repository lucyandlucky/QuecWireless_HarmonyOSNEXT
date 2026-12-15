import { i18n } from '@kit.LocalizationKit';
import { PolicyType } from '@quec-app-business/privacy-policy-api';

import { IPolicyDocument } from '../model/PolicyDocument';
import { IPolicyTermDto } from '../service/PolicyTermDto';
import { PolicyApi, IPolicyDataSource } from '../service/PolicyApi';

function getCurrentLanguage(): string {
  return i18n.System.getSystemLanguage()
}

export class PolicyRepository {
  private readonly api: IPolicyDataSource
  private readonly languageProvider: () => string

  constructor() {
    this.api = new PolicyApi()
    this.languageProvider = getCurrentLanguage
  }

  private normalizeUrl(value?: string | null): string {
    return value?.trim() ?? ''
  }

  public async getLatest(type: PolicyType): Promise<IPolicyDocument> {
    const term: IPolicyTermDto = await this.api.getLatest(type)

    const language: string = this.languageProvider().toLowerCase()
    const isChinese: boolean = language.startsWith('zh')

    const htmlUrl: string = this.normalizeUrl(isChinese ? term.htmlCnFileUrl : term.htmlEnFileUrl)
    const pdfUrl: string = this.normalizeUrl(isChinese ? term.pdfCnFileUrl : term.pdfEnFileUrl)

    if (htmlUrl.length === 0) {
      throw new Error('Policy HTML URl is empty')
    }

    return { htmlUrl, pdfUrl }
  }
}
