import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

// https://vite.dev/config/
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5175,
    strictPort: true,
    proxy: {
      '/api/books': {
        target: 'https://www.googleapis.com/books/v1/volumes',
        changeOrigin: true,
        rewrite: (path) => path.replace(/^\/api\/books/, ''),
      },
    },
  },
})
