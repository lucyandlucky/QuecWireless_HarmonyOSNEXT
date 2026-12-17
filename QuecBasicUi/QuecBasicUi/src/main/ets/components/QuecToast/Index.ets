import { ComponentContent } from '@kit.ArkUI'

export interface IQuecToastOptions {
  icon?: Resource
  duration?: number
}

interface IQuecToastData {
  message: ResourceStr
  icon?: Resource
  opacity: number
}

const TOAST_FADE_DURATION = 200

@Builder
function buildQuecToast(data: IQuecToastData) {
  Column({ space: 14 }) {
    if (data.icon !== undefined) {
      Image(data.icon)
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain)
    }
    Text(data.message)
      .fontColor(Color.White)
      .fontSize(14)
      .lineHeight(20)
      .textAlign(TextAlign.Center)
  }
  .width(data.icon === undefined ? undefined : 120)
  .constraintSize({
    minWidth: 100,
    minHeight: data.icon === undefined ? 50 : 120,
    maxWidth: '80%'
  })
  .justifyContent(FlexAlign.Center)
  .padding(data.icon === undefined
    ? { left: 15, right: 15, top: 12, bottom: 12 }
    : { left: 12, right: 12, top: 20, bottom: 18 })
  .backgroundColor($r('app.color.quec_feedback_background'))
  .borderRadius(data.icon === undefined ? 10 : 16)
  .opacity(data.opacity)
  .hitTestBehavior(HitTestMode.Transparent)
}

export class QuecToast {
  private static dismissCurrent: (() => void) | undefined

  public static show(owner: BaseCustomComponent, message: ResourceStr, options?: number | IQuecToastOptions): void {
    const requestedDuration = typeof options === 'number' ? options : options?.duration ?? 2000
    const duration = Number.isFinite(requestedDuration) ? Math.max(0, requestedDuration) : 0
    const fadeDuration = Math.min(TOAST_FADE_DURATION, duration / 2)
    const icon = typeof options === 'number' ? undefined : options?.icon
    const uiContext = owner.getUIContext()
    const overlay = uiContext.getOverlayManager()
    QuecToast.dismissCurrent?.()

    const data: IQuecToastData = { message, icon, opacity: 0 }
    const content = new ComponentContent(uiContext, wrapBuilder<[IQuecToastData]>(buildQuecToast), data)
    try {
      overlay.addComponentContent(content)
    } catch (error) {
      content.dispose()
      throw (error as Error)
    }

    const dismiss = (): void => {
      if (QuecToast.dismissCurrent !== dismiss) {
        return
      }
      clearTimeout(timer)
      QuecToast.dismissCurrent = undefined
      try {
        overlay.removeComponentContent(content)
      } catch (error) {
        console.error(`[QuecToast] Dismiss failed: ${(error as Error).message}`)
      } finally {
        content.dispose()
      }
    }
    const fade = (opacity: number, curve: Curve, onFinish?: () => void): void => {
      try {
        uiContext.animateTo({ duration: fadeDuration, curve, onFinish }, () => {
          content.update({ message, icon, opacity })
        })
      } catch (error) {
        console.error(`[QuecToast] Fade failed: ${(error as Error).message}`)
        dismiss()
      }
    }
    const timer = setTimeout(() => {
      fade(0, Curve.EaseIn, dismiss)
    }, duration - fadeDuration)
    QuecToast.dismissCurrent = dismiss
    fade(1, Curve.EaseOut)
  }

  public static showSuccess(owner: BaseCustomComponent, message: ResourceStr, duration?: number): void {
    QuecToast.show(owner, message, { icon: $r('app.media.quec_toast_success'), duration })
  }
}
