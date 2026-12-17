export interface IQuecApiResponse<T> {
  code: number
  data?: T | null
  msg?: string
  extMsg?: Object | null
  subCode?: number
}
