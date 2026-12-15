import { QuecDigestUtils } from '@quec/encrypt';
import { GlobalConfig } from '@quec/common-tools'
import { QuecFormBody } from '@quec/network-v2';
import { QuecUserSdkConfig } from '../config/QuecUserSdkConfig'
import { QuecEncryptedPassword, QuecPasswordEncryptor } from './QuecPasswordEncryptor';

export class QuecLoginRequestBuilder {
  private readonly legacyConfig: QuecUserSdkConfig | undefined

  constructor(config?: QuecUserSdkConfig) {
    this.legacyConfig = config
  }

  private normalizeInternationalCode(value?: string): string {
    return value?.split('+').join('') ?? ''
  }

  private getUserDomain(): string {
    return this.legacyConfig?.userDomain ?? GlobalConfig.getUserDomain()
  }

  private getUserDomainSecret(): string {
    return this.legacyConfig?.userDomainSecret ?? GlobalConfig.getUserDomainSecret()
  }

  public buildEmailPasswordLogin(email: string, password: string): QuecFormBody {
    if (email.trim().length === 0) {
      throw new Error('Email must not be empty')
    }

    const encrypted: QuecEncryptedPassword = QuecPasswordEncryptor.encrypt(password)

    const signatureSource: string =
      email + encrypted.encryptedPassword + encrypted.random + this.getUserDomainSecret()
    const signature: string = QuecDigestUtils.sha256(signatureSource)

    if (signature.length === 0) {
      throw new Error('Failed to generate email login signature')
    }

    const formBody: QuecFormBody = {}
    formBody['email'] = email
    formBody['pwd'] = encrypted.encryptedPassword
    formBody['random'] = encrypted.random
    formBody['userDomain'] = this.getUserDomain()
    formBody['signature'] = signature

    return formBody
  }

  public buildPhonePasswordLogin(
    phone: string,
    password: string,
    internationalCode?: string
  ): QuecFormBody {
    if (phone.trim().length === 0) {
      throw new Error('Phone must not be empty')
    }
    const normalizedCode: string = this.normalizeInternationalCode(internationalCode)
    const encrypted: QuecEncryptedPassword = QuecPasswordEncryptor.encrypt(password)
    const signatureSource: string =
      normalizedCode + phone + encrypted.encryptedPassword + encrypted.random + this.getUserDomainSecret()
    const signature: string = QuecDigestUtils.sha256(signatureSource)

    if (signature.length === 0) {
      throw new Error('Failed to generate phone login signature')
    }

    const formBody: QuecFormBody = {}
    if (normalizedCode.length > 0) {
      formBody['internationalCode'] = normalizedCode
    }
    formBody['phone'] = phone
    formBody['pwd'] = encrypted.encryptedPassword
    formBody['random'] = encrypted.random
    formBody['userDomain'] = this.getUserDomain()
    formBody['signature'] = signature

    return formBody

  }
}
