import { router } from '@/router'
import { fetchLogin, fetchLogout, fetchUpdateToken } from '@/service'
import { clearAccessToken, setAccessToken } from '@/service/http/authToken'
import { local } from '@/utils'
import { useRouteStore } from './router'
import { useTabStore } from './tab'

interface AuthStatus {
  userInfo: Api.Login.Info | null
  token: string
}

/** 刷新令牌并发去重 */
let refreshPromise: Promise<boolean> | null = null

export const useAuthStore = defineStore('auth-store', {
  state: (): AuthStatus => {
    return {
      userInfo: local.get('tf_user_info'),
      // 访问令牌仅保存在内存中，页面刷新后通过 HttpOnly Cookie 刷新
      token: '',
    }
  },
  getters: {
    /** 是否登录 */
    isLogin(state) {
      return Boolean(state.token)
    },
  },
  actions: {
    /** 应用登录/刷新结果：访问令牌存内存，用户信息可缓存 */
    applyAuthData(data: Partial<Api.Login.LoginResult>) {
      if (data.accessToken) {
        this.token = data.accessToken
        setAccessToken(data.accessToken)
      }
      if (data.userInfo) {
        this.userInfo = data.userInfo
        local.set('tf_user_info', data.userInfo)
      }
    },

    /**
     * 使用 HttpOnly Cookie 中的刷新令牌换取新的访问令牌
     * @returns 是否刷新成功
     */
    async refreshAccessToken(): Promise<boolean> {
      if (refreshPromise) return refreshPromise
      refreshPromise = (async () => {
        try {
          const { isSuccess, data } = await fetchUpdateToken()
          if (isSuccess && data?.accessToken) {
            this.applyAuthData(data)
            return true
          }
          return false
        } catch {
          return false
        }
      })().finally(() => {
        refreshPromise = null
      })
      return refreshPromise
    },

    /**
     * 确保当前会话有效（内存无访问令牌时尝试用 Cookie 刷新）
     */
    async ensureAuth(): Promise<boolean> {
      if (this.token) return true
      return this.refreshAccessToken()
    },

    /**
     * 清除本地会话状态并跳转登录页（不请求登出接口）
     */
    async clearSession() {
      this.clearAuthStorage()
      clearAccessToken()
      const routeStore = useRouteStore()
      routeStore.resetRouteStore()
      const tabStore = useTabStore()
      tabStore.clearAllTabs()
      this.$reset()
      const route = unref(router.currentRoute)
      if (route.meta.requiresAuth !== false && route.name !== 'login') {
        router.push({
          name: 'login',
          query: {
            redirect: route.fullPath,
          },
        })
      }
    },

    /* 登录退出，重置用户信息等 */
    async logout() {
      // 调用后端登出接口，清理服务端 token 与 HttpOnly Cookie
      try {
        await fetchLogout()
      } catch {
        // 忽略登出接口错误
      }
      await this.clearSession()
    },

    clearAuthStorage() {
      // 同时清理旧版本可能遗留在 localStorage 中的令牌
      local.remove('tf_access_token')
      local.remove('tf_refresh_token')
      local.remove('tf_user_info')
    },

    /* 用户登录 */
    async login(username: string, password: string) {
      try {
        const { isSuccess, data } = await fetchLogin({ username, password })
        if (!isSuccess) return

        await this.handleLoginInfo(data)
      } catch {
        // 登录异常已由请求层统一处理
      }
    },

    /* 处理登录返回的数据 */
    async handleLoginInfo(data: Api.Login.LoginResult) {
      // 清理旧版遗留的 localStorage 令牌，访问令牌只保留在内存
      local.remove('tf_access_token')
      local.remove('tf_refresh_token')
      this.applyAuthData(data)

      // 添加路由和菜单
      const routeStore = useRouteStore()
      await routeStore.initAuthRoute()

      // 进行重定向跳转
      const route = unref(router.currentRoute)
      const query = route.query as { redirect?: string }
      router.push({
        path: query.redirect || '/',
      })
    },
  },
})
