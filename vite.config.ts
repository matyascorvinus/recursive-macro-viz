import { defineConfig } from 'vite'
import vue from '@vitejs/plugin-vue'
import { resolve } from 'path'

export default defineConfig({
  // Relative asset paths so the build works under GitHub Pages' /<repo>/ subpath
  // (routing is hash-based, so no server rewrites are needed).
  base: './',
  plugins: [vue()],
  resolve: {
    alias: {
      '@': resolve(__dirname, 'src'),
    },
  },
  worker: {
    format: 'es',
  },
  optimizeDeps: {
    exclude: ['@vite/client', '@vite/env'],
  },
})
