import type { App, Directive } from 'vue'
import { $t } from '@/utils'

const copyTextMap = new WeakMap<HTMLElement, string>()

export function install(app: App) {
  const { isSupported, copy } = useClipboard()
  const permissionWrite = usePermission('clipboard-write')

  function clipboardEnable() {
    if (!isSupported.value) {
      window.$message.error($t('components.copyText.unsupportedError'))
      return false
    }

    if (permissionWrite.value === 'denied') {
      window.$message.error($t('components.copyText.unpermittedError'))
      return false
    }
    return true
  }

  function copyHandler(this: HTMLElement) {
    if (!clipboardEnable()) return
    copy(copyTextMap.get(this) ?? '')
    window.$message.success($t('components.copyText.message'))
  }

  function updataClipboard(el: HTMLElement, text: string) {
    copyTextMap.set(el, text)
    el.removeEventListener('click', copyHandler)
    el.addEventListener('click', copyHandler)
  }

  const copyDirective: Directive<HTMLElement, string> = {
    mounted(el, binding) {
      updataClipboard(el, binding.value)
    },
    updated(el, binding) {
      updataClipboard(el, binding.value)
    },
    unmounted(el) {
      el.removeEventListener('click', copyHandler)
    },
  }
  app.directive('copy', copyDirective)
}
