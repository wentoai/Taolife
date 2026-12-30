import { useAuthStore } from '@/store'
import { ERROR_NO_TIP_STATUS, ERROR_STATUS } from './config'

type ErrorStatus = keyof typeof ERROR_STATUS

/**
 * @description: 处理请求成功，但返回后端服务器报错
 * @param {Response} response
 * @return {*}
 */
export function handleResponseError(response: Response, silent = false) {
  const error: Service.RequestError = {
    errorType: 'Response Error',
    code: 0,
    message: ERROR_STATUS.default,
    data: null,
  }
  const errorCode: ErrorStatus = response.status as ErrorStatus
  const message = ERROR_STATUS[errorCode] || ERROR_STATUS.default
  Object.assign(error, { code: errorCode, message })

  if (!silent) showError(error)

  return error
}

/**
 * @description:
 * @param {Record} data 接口返回的后台数据
 * @param {Service} config 后台字段配置
 * @param {boolean} silent 是否静默处理（不弹出错误提示）
 * @return {*}
 */
export function handleBusinessError(
  data: Record<string, unknown>,
  config: Required<Service.BackendConfig>,
  silent = false,
) {
  const { codeKey, msgKey } = config
  const error: Service.RequestError = {
    errorType: 'Business Error',
    code: data[codeKey] as Service.RequestCode,
    message: String(data[msgKey] ?? ''),
    data: data.data,
  }

  if (!silent) showError(error)

  return error
}

/**
 * @description: 统一成功和失败返回类型
 * @param {any} data
 * @param {boolean} isSuccess
 * @return {*} result
 */
export function handleServiceResult<T extends object>(data: T, isSuccess: boolean = true) {
  const result = {
    isSuccess,
    errorType: null,
    ...data,
  }
  return result
}

/**
 * @description: 处理接口token刷新
 * 刷新令牌由 HttpOnly Cookie 携带，刷新成功后仅更新内存中的访问令牌
 * @return {*}
 */
export async function handleRefreshToken(): Promise<boolean> {
  const authStore = useAuthStore()
  const success = await authStore.refreshAccessToken()
  if (!success) {
    await authStore.clearSession()
  }
  return success
}

export function showError(error: Service.RequestError) {
  // 如果error不需要提示,则跳过
  const code = Number(error.code)
  if (ERROR_NO_TIP_STATUS.includes(code)) return

  window.$message.error(error.message)
}
