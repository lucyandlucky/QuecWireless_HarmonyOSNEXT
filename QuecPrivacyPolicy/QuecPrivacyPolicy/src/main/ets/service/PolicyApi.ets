import { QuecApiUrl, QuecNetworkV2, IQuecPaaSResponse } from '@quec-app-sdk/network-v2';
import { PolicyType } from '@quec-app-business/privacy-policy-api';
import { IPolicyTermDto } from './PolicyTermDto';

const POLICY_APP_ID: string = '1'
const POLICY_PLATFORM: string = 'APP'

interface IPolicyLatestParams {
  type: PolicyType
  appId: string
  platform: string
}

export interface IPolicyDataSource {
  getLatest(type: PolicyType): Promise<IPolicyTermDto>
}

export class PolicyApi implements IPolicyDataSource {
  public async getLatest(type: PolicyType): Promise<IPolicyTermDto> {
    const params: IPolicyLatestParams = { type, appId: POLICY_APP_ID, platform: POLICY_PLATFORM }
    const response: IQuecPaaSResponse<IPolicyTermDto> = await QuecNetworkV2.getClient().get<IQuecPaaSResponse<IPolicyTermDto>>({
      url: QuecApiUrl.paas('/v2/contentagreement/enduserapi/terms/latest'),
      params
    })
    if (response.data === null || response.data === undefined) {
      throw new Error('Policy data is empty')
    }
    return response.data
  }
}
