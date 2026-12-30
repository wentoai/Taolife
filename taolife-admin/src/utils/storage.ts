const STORAGE_PREFIX = import.meta.env.VITE_STORAGE_PREFIX || ''

interface StorageData<T> {
  value: T
  expire: number | null
}

/**
 * 安全解析 JSON，避免本地缓存损坏导致应用启动崩溃
 */
function safeParse<T>(json: string | null): T | null {
  if (!json) return null
  try {
    return JSON.parse(json) as T
  } catch {
    return null
  }
}

function clearLocalStorage() {
  window.localStorage.clear()
}

function clearSessionStorage() {
  window.sessionStorage.clear()
}

/**
 * LocalStorage部分操作
 */
function createLocalStorage<T extends Storage.Local>() {
  // 默认缓存期限为7天

  function set<K extends keyof T>(key: K, value: T[K], expire: number = 60 * 60 * 24 * 7) {
    const storageData: StorageData<T[K]> = {
      value,
      expire: new Date().getTime() + expire * 1000,
    }
    const json = JSON.stringify(storageData)
    window.localStorage.setItem(`${STORAGE_PREFIX}${String(key)}`, json)
  }

  function get<K extends keyof T>(key: K) {
    const json = window.localStorage.getItem(`${STORAGE_PREFIX}${String(key)}`)
    if (!json) return null

    const storageData = safeParse<StorageData<T[K]>>(json)

    if (storageData) {
      const { value, expire } = storageData
      if (expire === null || expire >= Date.now()) return value
    }
    remove(key)
    return null
  }

  function remove(key: keyof T) {
    window.localStorage.removeItem(`${STORAGE_PREFIX}${String(key)}`)
  }

  return {
    set,
    get,
    remove,
    clear: clearLocalStorage,
  }
}
/**
 * sessionStorage部分操作
 */

function createSessionStorage<T extends Storage.Session>() {
  function set<K extends keyof T>(key: K, value: T[K]) {
    const json = JSON.stringify(value)
    window.sessionStorage.setItem(`${STORAGE_PREFIX}${String(key)}`, json)
  }
  function get<K extends keyof T>(key: K) {
    const json = window.sessionStorage.getItem(`${STORAGE_PREFIX}${String(key)}`)
    if (!json) return null

    const storageData = safeParse<T[K]>(json)

    if (storageData) return storageData

    return null
  }
  function remove(key: keyof T) {
    window.sessionStorage.removeItem(`${STORAGE_PREFIX}${String(key)}`)
  }
  return {
    set,
    get,
    remove,
    clear: clearSessionStorage,
  }
}

export const local = createLocalStorage()
export const session = createSessionStorage()
