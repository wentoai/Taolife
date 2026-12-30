import { resolve } from 'node:path'
import { defineConfig, loadEnv } from 'vite'
import { createVitePlugins } from './build/plugins'

// https://vitejs.dev/config/
export default defineConfig(({ mode, command }) => {
  // 根据当前工作目录中的 `mode` 加载 .env 文件
  const env = loadEnv(mode, __dirname, '') as ImportMetaEnv

  return {
    base: env.VITE_BASE_URL,
    plugins: createVitePlugins(env, command),
    resolve: {
      alias: {
        '@': resolve(__dirname, 'src'),
      },
    },
    server: {
      host: '0.0.0.0',
    },
    build: {
      target: 'esnext',
      reportCompressedSize: false, // 启用/禁用 gzip 压缩大小报告
      chunkSizeWarningLimit: 1000, // 提高警告限制到 1MB
      rolldownOptions: {
        output: {
          // 按依赖域拆分第三方库，避免主包过大
          codeSplitting: {
            groups: [
              {
                name: 'vue-vendor',
                test: /node_modules[\\/](?:vue|@vue|vue-router|pinia|pinia-plugin-persistedstate|vue-i18n|@vueuse)[\\/]/,
                priority: 50,
              },
              {
                name: 'pro-naive-ui',
                test: /node_modules[\\/]pro-naive-ui[\\/]/,
                priority: 45,
              },
              {
                name: 'naive-ui',
                test: /node_modules[\\/](?:naive-ui|@css-render|css-render|vooks|evtd|seemly|treemate|vdirs|async-validator|date-fns|@juggle)[\\/]/,
                priority: 40,
              },
              {
                name: 'echarts',
                test: /node_modules[\\/](?:echarts|zrender)[\\/]/,
                priority: 30,
              },
              {
                name: 'editor',
                test: /node_modules[\\/](?:md-editor-v3|quill|@codemirror|@lezer|dompurify)[\\/]/,
                priority: 25,
              },
              {
                name: 'vendor',
                test: /node_modules[\\/]/,
                priority: 1,
              },
            ],
          },
        },
      },
    },
    optimizeDeps: {
      include: ['echarts/core', 'md-editor-v3', 'quill'],
    },
  }
})
