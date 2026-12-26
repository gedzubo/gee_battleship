import { mount } from '@vue/test-utils'
import { expect, test, vi } from 'vitest'
import Show from '~/pages/vue_examples/show.vue'

// Head only works inside a running Inertia app, so replace it with an empty stand-in.
vi.mock('@inertiajs/vue3', () => ({ Head: { render: () => null } }))

test('names the selected cell', async () => {
  const page = mount(Show, { props: { rows: ['A', 'B'], columns: [1, 2] } })
  expect(page.text()).toContain('Select a cell.')

  await page.get('[aria-label="B2"]').trigger('click')

  expect(page.text()).toContain('You selected B2.')
})
