import { QuecDialog } from '../QuecDialog/Index'
import { IQuecDialogContent, IQuecDialogHandle } from '../QuecDialog/QuecDialogTypes'

export interface IQuecLoadingData {
  message?: ResourceStr
}

@Builder
function buildQuecLoading(content: IQuecDialogContent<IQuecLoadingData>) {
  Column({ space: 4 }) {
    LoadingProgress()
      .width(60)
      .height(60)
      .color(Color.White)
    if (content.data.message !== undefined) {
      Text(content.data.message)
        .fontSize(14)
        .lineHeight(20)
        .fontColor(Color.White)
        .textAlign(TextAlign.Center)
    }
  }
  .width('100%')
  .constraintSize({ minHeight: 120 })
  .justifyContent(FlexAlign.Center)
  .padding(12)
}

export class QuecLoading {
  public static show(
    owner: BaseCustomComponent,
    message?: ResourceStr
  ): IQuecDialogHandle<IQuecLoadingData> {
    const data: IQuecLoadingData = { message }
    return QuecDialog.showCenter(
      owner,
      wrapBuilder<[IQuecDialogContent<IQuecLoadingData>]>(buildQuecLoading),
      data,
      {
        width: 120,
        maxWidth: '85%',
        cornerRadius: 12,
        backgroundColor: $r('app.color.quec_feedback_background'),
        maskColor: Color.Transparent,
        closeOnMask: false,
        closeOnBack: false,
        dismissKeyboardOnOpen: true
      }
    )
  }
}
