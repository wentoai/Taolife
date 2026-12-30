<script setup lang="ts">
import { useAuthStore } from '@/store'
import { fetchMonitorMetrics } from '@/service/api/monitor'

const { userInfo } = useAuthStore()

const loading = ref(false)
const metrics = ref<Entity.MonitorMetrics | null>(null)

async function loadMetrics() {
  loading.value = true
  try {
    const res = await fetchMonitorMetrics()
    if (res.isSuccess && res.data) {
      metrics.value = res.data
    }
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  loadMetrics()
})

const business = computed(() => metrics.value?.business)
const jvm = computed(() => metrics.value?.jvm)
const http = computed(() => metrics.value?.http)
const dbPool = computed(() => metrics.value?.dbPool)

function formatNumber(value?: number) {
  return value ?? 0
}

function formatDuration(seconds?: number) {
  if (!seconds) return '0s'
  const d = Math.floor(seconds / 86400)
  const h = Math.floor((seconds % 86400) / 3600)
  const m = Math.floor((seconds % 3600) / 60)
  return [d ? `${d}天` : '', h ? `${h}小时` : '', `${m}分钟`].filter(Boolean).join(' ')
}
</script>

<template>
  <n-spin :show="loading">
    <n-grid :x-gap="16" :y-gap="16" :cols="3" item-responsive responsive="screen">
      <!-- 左侧主要内容区 - 移动端全宽，桌面端2/3宽 -->
      <n-gi span="3 m:2">
        <n-space vertical :size="16">
          <!-- 业务指标 -->
          <n-grid :x-gap="16" :y-gap="16" :cols="4" item-responsive responsive="screen">
            <n-gi span="2 l:1">
              <n-card>
                <n-thing>
                  <template #avatar>
                    <n-el>
                      <n-icon-wrapper :size="46" color="var(--success-color)" :border-radius="999">
                        <tf-icon :size="26" icon="icon-park-outline:user" />
                      </n-icon-wrapper>
                    </n-el>
                  </template>
                  <template #header>
                    <n-statistic label="累计注册用户">
                      <n-number-animation show-separator :from="0" :to="formatNumber(business?.userRegisterTotal)" />
                    </n-statistic>
                  </template>
                </n-thing>
              </n-card>
            </n-gi>
            <n-gi span="2 l:1">
              <n-card>
                <n-thing>
                  <template #avatar>
                    <n-el>
                      <n-icon-wrapper :size="46" color="var(--success-color)" :border-radius="999">
                        <tf-icon :size="26" icon="icon-park-outline:every-user" />
                      </n-icon-wrapper>
                    </n-el>
                  </template>
                  <template #header>
                    <n-statistic label="累计登录次数">
                      <n-number-animation show-separator :from="0" :to="formatNumber(business?.userLoginTotal)" />
                    </n-statistic>
                  </template>
                </n-thing>
              </n-card>
            </n-gi>
            <n-gi span="2 l:1">
              <n-card>
                <n-thing>
                  <template #avatar>
                    <n-el>
                      <n-icon-wrapper :size="46" color="var(--success-color)" :border-radius="999">
                        <tf-icon :size="26" icon="icon-park-outline:all-application" />
                      </n-icon-wrapper>
                    </n-el>
                  </template>
                  <template #header>
                    <n-statistic label="累计创建订单">
                      <n-number-animation show-separator :from="0" :to="formatNumber(business?.orderCreateTotal)" />
                    </n-statistic>
                  </template>
                </n-thing>
              </n-card>
            </n-gi>
            <n-gi span="2 l:1">
              <n-card>
                <n-thing>
                  <template #avatar>
                    <n-el>
                      <n-icon-wrapper :size="46" color="var(--success-color)" :border-radius="999">
                        <tf-icon :size="26" icon="icon-park-outline:star" />
                      </n-icon-wrapper>
                    </n-el>
                  </template>
                  <template #header>
                    <n-statistic label="累计 AI 请求">
                      <n-number-animation show-separator :from="0" :to="formatNumber(business?.aiRequestTotal)" />
                    </n-statistic>
                  </template>
                </n-thing>
              </n-card>
            </n-gi>
          </n-grid>

          <!-- 系统指标 -->
          <n-card title="系统运行指标">
            <n-descriptions :column="3" label-placement="left" bordered size="small">
              <n-descriptions-item label="每分钟请求数">
                {{ formatNumber(http?.requestsPerMinute) }}
              </n-descriptions-item>
              <n-descriptions-item label="平均响应时间"> {{ http?.avgResponseTimeMs ?? 0 }} ms </n-descriptions-item>
              <n-descriptions-item label="最大响应时间"> {{ http?.maxResponseTimeMs ?? 0 }} ms </n-descriptions-item>
              <n-descriptions-item label="堆内存使用率"> {{ jvm?.heapUsage ?? 0 }}% </n-descriptions-item>
              <n-descriptions-item label="活跃线程数">
                {{ formatNumber(jvm?.activeThreads) }}
              </n-descriptions-item>
              <n-descriptions-item label="运行时长">
                {{ formatDuration(jvm?.uptimeSeconds) }}
              </n-descriptions-item>
              <n-descriptions-item label="数据库连接活跃数">
                {{ formatNumber(dbPool?.activeConnections) }} / {{ formatNumber(dbPool?.maxConnections) }}
              </n-descriptions-item>
              <n-descriptions-item label="数据库连接池使用率"> {{ dbPool?.usage ?? 0 }}% </n-descriptions-item>
              <n-descriptions-item label="AI 平均耗时">
                {{ business?.aiRequestAvgTimeMs ?? 0 }} ms
              </n-descriptions-item>
            </n-descriptions>
          </n-card>
        </n-space>
      </n-gi>

      <!-- 右侧边栏 -->
      <n-gi span="3 m:1">
        <n-space vertical :size="16">
          <n-card title="当前管理员">
            <n-space vertical :size="12">
              <n-space align="center">
                <n-avatar round :size="48" :src="userInfo?.avatarUrl ?? undefined" />
                <div>
                  <div class="font-medium">{{ userInfo?.realName || userInfo?.username || '-' }}</div>
                  <n-text depth="3" class="text-sm">{{ userInfo?.roleNames?.join('、') || '-' }}</n-text>
                </div>
              </n-space>
              <n-divider style="margin: 4px 0" />
              <n-descriptions :column="1" label-placement="left" size="small">
                <n-descriptions-item label="用户名">
                  {{ userInfo?.username || '-' }}
                </n-descriptions-item>
                <n-descriptions-item label="权限数量">
                  {{ userInfo?.permissions?.length ?? 0 }}
                </n-descriptions-item>
              </n-descriptions>
            </n-space>
          </n-card>

          <n-grid :x-gap="16" :y-gap="16" :cols="2">
            <n-gi :span="1">
              <n-card>
                <n-flex vertical align="center">
                  <n-text depth="3"> 总请求数 </n-text>
                  <n-icon-wrapper :size="46" :border-radius="999">
                    <tf-icon :size="26" icon="icon-park-outline:all-application" />
                  </n-icon-wrapper>
                  <n-text strong class="text-2xl">{{ formatNumber(http?.totalRequests) }}</n-text>
                </n-flex>
              </n-card>
            </n-gi>
            <n-gi :span="1">
              <n-card>
                <n-flex vertical align="center">
                  <n-text depth="3"> 待处理连接 </n-text>
                  <n-el>
                    <n-icon-wrapper :size="46" color="var(--warning-color)" :border-radius="999">
                      <tf-icon :size="26" icon="icon-park-outline:list-bottom" />
                    </n-icon-wrapper>
                  </n-el>
                  <n-text strong class="text-2xl">{{ formatNumber(dbPool?.pendingThreads) }}</n-text>
                </n-flex>
              </n-card>
            </n-gi>
          </n-grid>

          <n-card title="指标更新时间">
            <n-text depth="3">{{ metrics?.timestamp || '暂无数据' }}</n-text>
            <template #action>
              <n-button size="small" secondary :loading="loading" @click="loadMetrics">刷新</n-button>
            </template>
          </n-card>
        </n-space>
      </n-gi>
    </n-grid>
  </n-spin>
</template>

<style scoped></style>
