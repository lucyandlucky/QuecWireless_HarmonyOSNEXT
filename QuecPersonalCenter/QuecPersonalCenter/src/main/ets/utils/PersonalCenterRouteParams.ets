import { HMParamType, HMRouterMgr } from '@hadss/hmrouter'
import { QuecUserService } from '@quec-app-sdk/user-sdk'

import { PersonalCenterUiState } from '../viewmodel/PersonalCenterUiState'

export class PersonalCenterRouteParams {
  state: PersonalCenterUiState

  constructor(state: PersonalCenterUiState) {
    this.state = state
  }
}

export function getPersonalCenterRouteState(): PersonalCenterUiState {
  const params = HMRouterMgr.getCurrentParam(HMParamType.routeParam) as PersonalCenterRouteParams | null
  if (params?.state !== undefined) {
    return params.state
  }
  const state: PersonalCenterUiState = new PersonalCenterUiState()
  state.user = QuecUserService.getInstance().getUserModel()
  return state
}
