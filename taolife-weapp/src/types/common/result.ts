/**
 * 统一响应结果类型
 * 与后端 ExceptionResult<T> 对应
 */

export interface ExceptionResult<T = unknown> {
  /** 响应状态码 */
  code: string
  /** 响应消息 */
  msg: string
  /** 响应数据 */
  data: T
  /** 响应体是否经过加密（API 加密开启时后端返回） */
  encrypted?: boolean
}
