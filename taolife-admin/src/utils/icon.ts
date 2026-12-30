import DOMPurify from 'dompurify'
import { Icon } from '@iconify/vue'
import { NIcon } from 'naive-ui'

const localSvgModules = import.meta.glob<string>('@/assets/svg-icons/*.svg', {
  query: '?raw',
  import: 'default',
  eager: true,
})

/**
 * 获取并净化本地 SVG 图标
 * 仅允许白名单字符的图标名，并对 SVG 做 XSS 净化
 */
export function getLocalIconSvg(icon?: string): string {
  if (!icon || !icon.startsWith('local:')) return ''
  const svgName = icon.replace('local:', '')
  if (!/^[a-zA-Z0-9_-]+$/.test(svgName)) return ''
  const svg = localSvgModules[`/src/assets/svg-icons/${svgName}.svg`]
  if (!svg) return ''
  return DOMPurify.sanitize(svg, { USE_PROFILES: { svg: true, svgFilters: true } })
}

export function renderIcon(icon?: string, props?: import('naive-ui').IconProps) {
  if (!icon) return

  return () => createIcon(icon, props)
}

export function createIcon(icon?: string, props?: import('naive-ui').IconProps) {
  if (!icon) return

  if (icon.startsWith('local:')) {
    const target = getLocalIconSvg(icon)
    if (!target) return h(NIcon, props)
    return h(NIcon, { ...props, innerHTML: target })
  }
  return h(NIcon, props, { default: () => h(Icon, { icon }) })
}
