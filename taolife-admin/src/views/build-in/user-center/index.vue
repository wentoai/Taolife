<script setup lang="ts">
import { useAuthStore } from '@/store'

const authStore = useAuthStore()

const userInfo = computed(() => authStore.userInfo)
</script>

<template>
  <n-space vertical>
    <n-card title="个人信息">
      <n-space size="large" align="center">
        <n-avatar round :size="128" :src="userInfo?.avatarUrl ?? undefined" />

        <n-descriptions label-placement="left" :column="2">
          <n-descriptions-item label="用户名">
            {{ userInfo?.username || '-' }}
          </n-descriptions-item>
          <n-descriptions-item label="真实姓名">
            {{ userInfo?.realName || '-' }}
          </n-descriptions-item>
          <n-descriptions-item label="角色">
            {{ userInfo?.roleNames?.join('、') || '-' }}
          </n-descriptions-item>
          <n-descriptions-item label="权限数量">
            {{ userInfo?.permissions?.length ?? 0 }}
          </n-descriptions-item>
        </n-descriptions>
      </n-space>
    </n-card>
  </n-space>
</template>
