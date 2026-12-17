import { QuecDeviceListParamsModel, IQuecDeviceModel, QuecDeviceService } from '@quec-app-sdk/device-sdk'

const PAGE_SIZE: number = 20

@ObservedV2
export class DeviceListViewModel {
  @Trace deviceList: IQuecDeviceModel[] = []
  @Trace loading: boolean = false
  @Trace refreshing: boolean = false
  @Trace loadingMore: boolean = false
  @Trace hasNextPage: boolean = false

  private initialized: boolean = false
  private hasLoaded: boolean = false
  private pageNumber: number = 0
  private requestVersion: number = 0

  private createParams(page: number): QuecDeviceListParamsModel {
    const params = new QuecDeviceListParamsModel()
    params.page = page
    params.pageSize = PAGE_SIZE
    return params
  }

  private mergeDevices(previous: IQuecDeviceModel[], incoming: IQuecDeviceModel[]): IQuecDeviceModel[] {
    const devices: IQuecDeviceModel[] = []
    const indexes = new Map<string, number>()
    for (const device of previous.concat(incoming)) {
      const key = DeviceListViewModel.deviceKey(device)
      const index = indexes.get(key)
      if (key.length > 0 && index !== undefined) {
        devices[index] = device
      } else {
        if (key.length > 0) {
          indexes.set(key, devices.length)
        }
        devices.push(device)
      }
    }
    return devices
  }

  public init(): void {
    if (this.initialized) {
      return
    }
    this.initialized = true
    this.refresh()
  }

  public dispose(): void {
    // 组件销毁后忽略尚未返回的请求。
    this.requestVersion++
    this.initialized = false
    this.loading = false
    this.refreshing = false
    this.loadingMore = false
  }

  public async refresh(): Promise<void> {
    if (this.loading || this.refreshing) {
      return
    }
    // 刷新可以替代正在进行的分页请求，旧分页结果不得再追加。
    const version = ++this.requestVersion
    this.loading = !this.hasLoaded
    this.refreshing = this.hasLoaded
    this.loadingMore = false
    try {
      const response = await QuecDeviceService.getInstance().getDeviceList(this.createParams(1))
      if (version !== this.requestVersion) {
        return
      }
      this.deviceList = this.mergeDevices([], response.data.list)
      this.pageNumber = response.data.pageNum
      this.hasNextPage = response.data.hasNextPage && response.data.list.length > 0
      this.hasLoaded = true
    } catch (_) {
      return
    } finally {
      if (version === this.requestVersion) {
        this.loading = false
        this.refreshing = false
      }
    }
  }

  public async loadMore(): Promise<void> {
    if (this.loading || this.refreshing || this.loadingMore || !this.hasNextPage) {
      return
    }
    const version = ++this.requestVersion
    this.loadingMore = true
    try {
      const response = await QuecDeviceService.getInstance().getDeviceList(this.createParams(this.pageNumber + 1))
      if (version !== this.requestVersion) {
        return
      }
      this.deviceList = this.mergeDevices(this.deviceList, response.data.list)
      this.pageNumber = response.data.pageNum
      this.hasNextPage = response.data.hasNextPage && response.data.list.length > 0
    } catch (_) {
      return
    } finally {
      if (version === this.requestVersion) {
        this.loadingMore = false
      }
    }
  }

  public static deviceKey(device: IQuecDeviceModel): string {
    const pk = device.productKey ?? ''
    const dk = device.deviceKey ?? ''
    return pk.length > 0 && dk.length > 0 ? `${pk.length}:${pk}${dk.length}:${dk}` : ''
  }
}
