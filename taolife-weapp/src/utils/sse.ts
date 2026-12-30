/**
 * SSE 流式请求工具
 * 基于 uni.request enableChunked 实现 SSE 逐 chunk 接收，支持 401 自动重新登录后重试一次
 */

import { getToken } from '@/utils/storage'
import { BASE_URL } from '@/utils/config'
import { handleAuthError } from '@/utils/authManager'

interface ChunkedRequestTask extends UniApp.RequestTask {
  onChunkReceived?: (callback: (response: { data: ArrayBuffer | Uint8Array }) => void) => void
}

interface SSEEventData {
  content?: string
  error?: string
  code?: string
  msg?: string
}

/** SSE 流式回调 */
export interface SSECallbacks {
  onMessage: (content: string) => void
  onError: (error: string) => void
  onCompleted: () => void
  onThinking?: (content: string) => void
}

/**
 * 创建 SSE 流式请求
 *
 * @param path 接口路径（会拼接 BASE_URL）
 * @param data 请求参数
 * @param callbacks 流式回调
 * @returns 取消请求的函数
 */
export const createSseRequest = (path: string, data: object, callbacks: SSECallbacks): (() => void) => {
  let task: ChunkedRequestTask | null = null
  let aborted = false
  let finished = false
  let buffer = ''
  let decoder = new TextDecoder('utf-8')

  const start = (isRetry: boolean) => {
    buffer = ''
    finished = false
    decoder = new TextDecoder('utf-8')
    const token = getToken()

    const requestTask = uni.request({
      url: `${BASE_URL}${path}`,
      method: 'POST',
      header: {
        'Content-Type': 'application/json',
        Authorization: token ? `Bearer ${token}` : '',
      },
      data: data as UniApp.RequestOptions['data'],
      enableChunked: true,
      responseType: 'text',
      success: async (res) => {
        if (aborted || finished) return
        // 访问令牌过期：尝试静默重新登录后重试一次
        if (res.statusCode === 401 && !isRetry) {
          finished = true
          const retrySuccess = await handleAuthError()
          if (aborted) return
          if (retrySuccess) {
            start(true)
            return
          }
          callbacks.onError('F12000')
          return
        }
        finished = true
        // 非 2xx 响应：尝试按 JSON 错误响应解析
        if (res.statusCode < 200 || res.statusCode >= 300) {
          const raw = buffer.trim() || (typeof res.data === 'string' ? res.data : JSON.stringify(res.data || {}))
          try {
            const errorData = JSON.parse(raw) as SSEEventData
            callbacks.onError(errorData.code || errorData.msg || '请求失败')
          } catch {
            callbacks.onError(res.statusCode === 401 ? 'F12000' : '请求失败')
          }
          return
        }
        // 刷新流式解码器尾部残留字节
        buffer += decoder.decode()
        if (buffer.trim()) {
          // 非 SSE 响应：后端直接返回 JSON 错误（如配额超限）
          const trimmed = buffer.trim()
          if (trimmed.startsWith('{') && !trimmed.includes('event:')) {
            try {
              const errorData = JSON.parse(trimmed) as SSEEventData
              if (errorData.code) {
                callbacks.onError(errorData.code)
                return
              }
            } catch {
              /* 不是合法 JSON，走 SSE 解析 */
            }
          }
          parseSSEChunk(buffer, callbacks)
          buffer = ''
        }
      },
      fail: (err) => {
        if (aborted || finished) return
        finished = true
        console.error('[SSE] 请求失败:', err)
        callbacks.onError('网络错误，请检查网络连接')
      },
    }) as ChunkedRequestTask
    task = requestTask

    requestTask.onChunkReceived?.((response) => {
      if (aborted) return
      try {
        const uint8 =
          response.data instanceof ArrayBuffer ? new Uint8Array(response.data) : new Uint8Array(response.data)
        buffer += decoder.decode(uint8, { stream: true })
        buffer = parseSSEChunk(buffer, callbacks)
      } catch (e) {
        console.error('[SSE] chunk 解码失败:', e)
      }
    })
  }

  start(false)

  return () => {
    aborted = true
    finished = true
    task?.abort()
  }
}

/**
 * 增量解析 SSE chunk
 * SSE 事件格式: event:xxx\ndata:yyy\n\n
 */
const parseSSEChunk = (buffer: string, callbacks: SSECallbacks): string => {
  const { onError, onCompleted, onThinking } = callbacks
  // 兼容 CRLF
  const normalized = buffer.replace(/\r\n/g, '\n')
  const parts = normalized.split('\n\n')
  const remaining = parts.pop() || ''

  for (let index = 0; index < parts.length; index++) {
    const part = parts[index]
    if (!part.trim()) continue

    let eventName = 'message'
    let dataLine = ''

    for (const line of part.split('\n')) {
      if (line.startsWith('event:')) {
        eventName = line.substring(6).trim()
      } else if (line.startsWith('data:')) {
        dataLine = line.substring(5).trim()
      }
    }

    if (!dataLine) continue

    let parsed: SSEEventData
    try {
      parsed = JSON.parse(dataLine) as SSEEventData
    } catch {
      // JSON 不完整（跨 chunk 截断）：保留当前事件及后续未处理部分，等待下一个 chunk
      return [part, ...parts.slice(index + 1), remaining].join('\n\n')
    }

    if (eventName === 'done') {
      onCompleted()
    } else if (eventName === 'error') {
      onError(parsed.error || '未知错误')
    } else if (eventName === 'thinking') {
      if (parsed.content && onThinking) onThinking(parsed.content)
    } else if (parsed.content) {
      callbacks.onMessage(parsed.content)
    }
  }

  return remaining
}
