import { QuecApiUrl, QuecFormBody, QuecNetworkV2, IQuecPaaSResponse } from '@quec-app-sdk/network-v2'
import { IQuecLoginTokenData, IQuecUserModel } from '../model/QuecUserModel'

export interface IQuecUserDataSource {
  loginByEmail(formBody: QuecFormBody): Promise<IQuecPaaSResponse<IQuecLoginTokenData>>

  loginByPhone(formBody: QuecFormBody): Promise<IQuecPaaSResponse<IQuecLoginTokenData>>

  getUserInfo(): Promise<IQuecPaaSResponse<IQuecUserModel>>

  logout(): Promise<IQuecPaaSResponse<void>>
}

export class QuecUserApi implements IQuecUserDataSource {
  public loginByEmail(formBody: QuecFormBody): Promise<IQuecPaaSResponse<IQuecLoginTokenData>> {
    return QuecNetworkV2.getClient().post<IQuecPaaSResponse<IQuecLoginTokenData>>({
      url: QuecApiUrl.paas('/v2/enduser/enduserapi/emailPwdLogin'), formBody
    })
  }

  public loginByPhone(formBody: QuecFormBody): Promise<IQuecPaaSResponse<IQuecLoginTokenData>> {
    return QuecNetworkV2.getClient().post<IQuecPaaSResponse<IQuecLoginTokenData>>({
      url: QuecApiUrl.paas('/v2/enduser/enduserapi/phonePwdLogin'), formBody
    })
  }

  public getUserInfo(): Promise<IQuecPaaSResponse<IQuecUserModel>> {
    return QuecNetworkV2.getClient().get<IQuecPaaSResponse<IQuecUserModel>>({
      url: QuecApiUrl.paas('/v2/enduser/enduserapi/userInfo')
    })
  }

  public logout(): Promise<IQuecPaaSResponse<void>> {
    return QuecNetworkV2.getClient().delete<IQuecPaaSResponse<void>>({
      url: QuecApiUrl.paas('/v2/enduser/enduserapi/userLogout')
    })
  }
}
