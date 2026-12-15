import { IQuecPaaSListResponse } from '@quec-app-sdk/network-v2'

import { QuecDeviceListParamsModel } from '../model/QuecDeviceListParamsModel'
import { IQuecDeviceModel } from '../model/QuecDeviceModel'
import { QuecDeviceApi } from './QuecDeviceApi'

export class QuecDeviceService {
  private static instance: QuecDeviceService | undefined
  private readonly api: QuecDeviceApi

  private constructor() {
    this.api = new QuecDeviceApi()
  }

  public static getInstance(): QuecDeviceService {
    if (QuecDeviceService.instance === undefined) {
      QuecDeviceService.instance = new QuecDeviceService()
    }
    return QuecDeviceService.instance
  }

  public async getDeviceList(
    params: QuecDeviceListParamsModel = new QuecDeviceListParamsModel()
  ): Promise<IQuecPaaSListResponse<IQuecDeviceModel>> {
    const response = await this.api.getDeviceList(params)

    for (const device of response.data.list) {
      // 未提供能力位时按默认能力位处理
      if ((device.capabilitiesBitmask ?? 0) === 0) {
        device.capabilitiesBitmask = 1
      }
      device.isShared = device.shareCode !== undefined && device.shareCode !== null && device.shareCode.length > 0
    }
    return response
  }
}
