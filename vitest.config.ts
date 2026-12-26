import vue from '@vitejs/plugin-vue'
import { defineConfig } from 'vitest/config'

// Separate from vite.config.ts, because component tests don't need Rails or Inertia.
export default defineConfig({
  plugins: [vue()],
  // Read the ~ shortcut from tsconfig.json.
  resolve: { tsconfigPaths: true },
  test: {
    environment: 'jsdom',
    include: ['test/frontend/**/*.test.ts'],
  },
})
