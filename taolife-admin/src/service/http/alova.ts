import { createAlova } from 'alova'
import { createServerTokenAuthentication } from 'alova/client'
import adapterFetch from 'alova/fetch'
import VueHook from 'alova/vue'
import type { VueHookType } from 'alova/vue'
import { DEFAULT_ALOVA_OPTIONS, DEFAULT_BACKEND_OPTIONS } from './config'
import { handleBusinessError, handleRefreshToken, handleResponseError, handleServiceResult } from './handle'
import { encryptRequest, decryptResponse } from './crypto'
import { getAccessToken } from './authToken'

// 存储当前请求的 AES 密钥，用于响应解密
const requestAesKeyMap = new WeakMap<object, Uint8Array>()

const { onAuthRequired, onResponseRefreshToken } = createServerTokenAuthentication<VueHookType>({
  // 服务端判定token过期
  refreshTokenOnSuccess: {
    // 当服务端返回401时，表示token过期
    isExpired: async (response, method) => {
      if (method.meta?.isExpired) return false
      if (response.status === 401) return true
      try {
        const res = await response.clone().json()
        return res?.code === 401
      } catch {
        return false
      }
    },

    // 当token过期时触发，在此函数中触发刷新token
    handler: async (_response, method) => {
      // 此处采取限制，防止过期请求无限循环重发
      if (!method.meta) method.meta = { isExpired: true }
      else method.meta.isExpired = true

      const success = await handleRefreshToken()
      // 刷新失败时静默处理，避免重试请求再次弹出错误提示
      if (!success) method.meta.silent = true
    },
  },
  // 添加token到请求头（访问令牌仅存内存，刷新令牌由 HttpOnly Cookie 携带）
  assignToken: (method) => {
    const token = getAccessToken()
    if (token) {
      method.config.headers.Authorization = `Bearer ${token}`
    }
  },
})

// docs path of alova.js https://alova.js.org/
export function createAlovaInstance(alovaConfig: Service.AlovaConfig, backendConfig?: Service.BackendConfig) {
  const resolvedBackendConfig = { ...DEFAULT_BACKEND_OPTIONS, ...backendConfig }
  const resolvedAlovaConfig = { ...DEFAULT_ALOVA_OPTIONS, ...alovaConfig }

  return createAlova({
    statesHook: VueHook,
    // 携带 HttpOnly 刷新令牌 Cookie
    requestAdapter: adapterFetch({
      customFetch: (input, init) => fetch(input, { ...init, credentials: 'include' }),
    }),
    cacheFor: null,
    baseURL: resolvedAlovaConfig.baseURL,
    timeout: resolvedAlovaConfig.timeout,

    beforeRequest: onAuthRequired(async (method) => {
      if (method.meta?.isFormPost) {
        method.config.headers['Content-Type'] = 'application/x-www-form-urlencoded'
        method.data = new URLSearchParams(method.data as URLSearchParams).toString()
      }

      // 加密请求体
      const bodyStr = method.data ? (typeof method.data === 'string' ? method.data : JSON.stringify(method.data)) : ''
      const url = new URL(method.url, 'http://localhost')
      const path = url.pathname
      const { headers, body: encryptedBody, aesKey } = await encryptRequest(method.type, path, bodyStr)
      if (aesKey.length > 0) {
        Object.assign(method.config.headers, headers)
        method.data = encryptedBody
        requestAesKeyMap.set(method, aesKey)
      }

      alovaConfig.beforeRequest?.(method)
    }),
    responded: onResponseRefreshToken({
      // 请求成功的拦截器
      onSuccess: async (response, method) => {
        const { status } = response

        if (status === 200) {
          // 返回blob数据
          if (method.meta?.isBlob) return response.blob()

          // 返回json数据
          let apiData = await response.json()

          // 解密加密响应
          const aesKey = requestAesKeyMap.get(method)
          if (apiData?.encrypted && aesKey) {
            apiData = await decryptResponse(apiData, aesKey)
            requestAesKeyMap.delete(method)
          }
          // 请求成功
          if (apiData[resolvedBackendConfig.codeKey] === resolvedBackendConfig.successCode)
            return handleServiceResult(apiData)

          // 业务请求失败
          const errorResult = handleBusinessError(apiData, resolvedBackendConfig, Boolean(method.meta?.silent))
          return handleServiceResult(errorResult, false)
        }
        // 接口请求失败
        const errorResult = handleResponseError(response, Boolean(method.meta?.silent))
        return handleServiceResult(errorResult, false)
      },
      onError: (error, method) => {
        if (!method.meta?.silent) {
          const tip = `[${method.type}] - [${method.url}] - ${error.message}`
          window.$message?.warning(tip)
        }
        // 抛出错误，避免调用方把失败的请求当成成功响应继续解构
        throw error
      },

      onComplete: async (_method) => {
        // 处理请求完成逻辑
      },
    }),
  })
}
