export interface IQuecApiResponse<T> {
  code: number
  msg?: string
  data?: T | null
  subCode?: number
}