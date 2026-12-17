export interface IQuecPaaSResponse<T> {
  code: number
  msg: string
  data: T
  extMsg: Object | null
}
