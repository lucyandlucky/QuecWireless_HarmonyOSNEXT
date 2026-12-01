import { UIContext } from '@kit.ArkUI'
import { resolveQuecDialogOptions } from './QuecDialogConfig'
import { QuecDialogCore } from './QuecDialogCore'
import { IQuecDialogContent, IQuecDialogHandle, IQuecDialogOptions } from './QuecDialogTypes'

/** No global UIContext, root placeholder or required initialization. */
export class QuecDialog {
  static showCenter<T extends Object>(
    owner: UIContext | BaseCustomComponent,
    builder: WrappedBuilder<[IQuecDialogContent<T>]>,
    data: T,
    options?: IQuecDialogOptions
  ): IQuecDialogHandle<T> {
    return new QuecDialogCore(owner, builder, data, resolveQuecDialogOptions('center', options))
  }

  static showBottom<T extends Object>(
    owner: UIContext | BaseCustomComponent,
    builder: WrappedBuilder<[IQuecDialogContent<T>]>,
    data: T,
    options?: IQuecDialogOptions
  ): IQuecDialogHandle<T> {
    return new QuecDialogCore(owner, builder, data, resolveQuecDialogOptions('bottom', options))
  }
}
