/**
 * Re-export @om/uni-base utilities
 * 请求统一使用应用层 @/utils/request
 */
export { setStorageKeyPrefix, getToken, setToken, removeToken } from '@om/uni-base'
export { formatCount, parseTagsJson, parseTagsCsv, formatDate } from '@om/uni-base'
export { getCapsulePosition, getNavbarHeight, getNavbarTop } from '@om/uni-base'
export { BASE_URL } from './config'
export { isAuth, enAuth, handleAuthError, launchSilentLogin, checkLocalAuthState, onLoginSuccess } from './authManager'
