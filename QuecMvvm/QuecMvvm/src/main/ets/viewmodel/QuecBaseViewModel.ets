import {
  IQuecDialogHandle, IQuecLoadingData, IQuecToastOptions, QuecLoading, QuecToast
} from '@quec-app-basic/basic-ui'

export class QuecBaseViewModel {
  private context: BaseCustomComponent | undefined
  private loading: IQuecDialogHandle<IQuecLoadingData> | undefined

  public get isBound(): boolean {
    return this.context !== undefined
  }

  public bind(context: BaseCustomComponent): void {
    if (this.context !== context) {
      this.unbind()
      this.context = context
    }
  }

  public unbind(): void {
    this.context = undefined
    this.hideLoading()
    this.loading = undefined
  }

  public showLoading(message?: ResourceStr): void {
    if (this.context === undefined || this.loading !== undefined) {
      return
    }
    const loading = QuecLoading.show(this.context, message)
    this.loading = loading
    loading.ready.catch((error: Error) => {
      console.error(`[QuecBaseViewModel] Open loading failed: ${error.message}`)
    })
  }

  public async hideLoading(): Promise<void> {
    const loading = this.loading
    if (loading === undefined) {
      return
    }
    try {
      await loading.close()
      if (this.loading === loading) {
        this.loading = undefined
      }
    } catch (error) {
      console.error(`[QuecBaseViewModel] Close loading failed: ${(error as Error).message}`)
    }
  }

  public showToast(message: ResourceStr, options?: number | IQuecToastOptions): void {
    const context = this.context
    if (context === undefined) {
      return
    }
    try {
      QuecToast.show(context, message, options)
    } catch (error) {
      console.error(`[QuecBaseViewModel] Show toast failed: ${(error as Error).message}`)
    }
  }
}
