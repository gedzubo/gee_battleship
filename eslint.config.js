import { defineConfigWithVueTs, vueTsConfigs } from '@vue/eslint-config-typescript'
import prettier from 'eslint-config-prettier'
import pluginVue from 'eslint-plugin-vue'

export default defineConfigWithVueTs(
  { ignores: ['node_modules', 'public', 'tmp', 'vendor', 'coverage'] },
  pluginVue.configs['flat/recommended'],
  vueTsConfigs.recommended,
  {
    // Inertia names pages after their Rails action, such as show.vue.
    files: ['app/frontend/pages/**/*.vue'],
    rules: { 'vue/multi-word-component-names': 'off' },
  },
  // Turns off the rules that would disagree with Prettier. Keep this last.
  prettier,
)
