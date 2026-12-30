<script setup lang="ts">
import { Icon } from '@iconify/vue'
import { getLocalIconSvg } from '@/utils/icon'

interface iconPorps {
  /* 图标名称 */
  icon?: string
  /* 图标颜色 */
  color?: string
  /* 图标大小 */
  size?: number
  /* 图标深度 */
  depth?: 1 | 2 | 3 | 4 | 5
}
const { size = 18, icon } = defineProps<iconPorps>()

const isLocal = computed(() => {
  return icon && icon.startsWith('local:')
})

const localSvg = computed(() => (isLocal.value ? getLocalIconSvg(icon) : ''))
</script>

<template>
  <n-icon v-if="icon" :size="size" :depth="depth" :color="color">
    <template v-if="isLocal">
      <i v-html="localSvg" />
    </template>
    <template v-else>
      <Icon :icon="icon" />
    </template>
  </n-icon>
</template>
