/**
 * 从 unknown 异常中提取可展示的错误信息
 */
export function getErrorMessage(error: unknown, fallback: string): string {
  if (typeof error === 'string' && error) return error
  if (typeof error === 'object' && error !== null) {
    const record = error as { msg?: unknown; message?: unknown }
    if (typeof record.msg === 'string' && record.msg) return record.msg
    if (typeof record.message === 'string' && record.message) return record.message
  }
  return fallback
}
