import { IQuecDeviceModel } from '@quec-app-sdk/device-sdk'

@ObservedV2
export class DeviceListUiState {
  @Trace deviceList: IQuecDeviceModel[] = []
  @Trace loading: boolean = false
  @Trace refreshing: boolean = false
  @Trace loadingMore: boolean = false
  @Trace hasNextPage: boolean = false
}
