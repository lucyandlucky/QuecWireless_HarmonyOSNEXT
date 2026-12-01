import { IQuecPanelInfo } from '../model/QuecPanelInfo'

export const PANEL_SERVICE: string = 'quec.panel'

export interface IQuecPanelService {
  loadPanel(info: IQuecPanelInfo): void
}
