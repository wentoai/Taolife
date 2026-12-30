<script setup lang="ts">
import type { DropdownOption } from 'naive-ui'
import type { RouteLocationNormalized } from 'vue-router'
import { useTabStore } from '@/store'
import { renderIcon } from '@/utils'

interface DropTabOption {
  name?: string
  meta?: { title?: string; icon?: string }
  fullPath?: string
}

const tabStore = useTabStore()

const { t } = useI18n()

function renderDropTabsLabel(option: DropdownOption) {
  const tab = option as unknown as DropTabOption
  return t(`route.${String(tab.name)}`, tab.meta?.title ?? '')
}

function renderDropTabsIcon(option: DropdownOption) {
  const tab = option as unknown as DropTabOption
  return renderIcon(tab.meta?.icon)?.()
}

const router = useRouter()
function handleDropTabs(_key: string, option: DropdownOption) {
  const tab = option as unknown as RouteLocationNormalized
  router.push(tab.fullPath ?? tab.path)
}
</script>

<template>
  <n-dropdown
    :options="tabStore.allTabs"
    :render-label="renderDropTabsLabel"
    :render-icon="renderDropTabsIcon"
    trigger="click"
    size="small"
    key-field="fullPath"
    @select="handleDropTabs"
  >
    <CommonWrapper>
      <icon-park-outline-application-menu />
    </CommonWrapper>
  </n-dropdown>
</template>

<style scoped></style>
