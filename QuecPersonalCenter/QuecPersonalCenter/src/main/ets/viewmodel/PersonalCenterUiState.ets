import { IQuecUserModel } from '@quec-app-sdk/user-sdk'

@ObservedV2
export class PersonalCenterUiState {
  @Trace user: IQuecUserModel | undefined = undefined
  @Trace loadingUser: boolean = false
  @Trace isLoggingOut: boolean = false
}
