import { router } from '@inertiajs/vue3'
import { mount } from '@vue/test-utils'
import { beforeEach, expect, test, vi } from 'vitest'
import Show from '~/pages/matches/show.vue'

// These only work inside a running Inertia app.
vi.mock('@inertiajs/vue3', () => ({ Head: { render: () => null }, router: { post: vi.fn() } }))

beforeEach(() => {
  vi.clearAllMocks()
  // jsdom can't open dialogs.
  HTMLDialogElement.prototype.showModal = vi.fn()
})

function mountMatch(props = {}) {
  return mount(Show, {
    props: {
      id: 7,
      opponent: { username: 'Bob', online: true },
      result: null,
      rows: ['A', 'B'],
      columns: [1, 2],
      fleet: [{ type: 'destroyer', name: 'Destroyer', size: 2 }],
      ...props,
    },
  })
}

test('shows whether the opponent is online', async () => {
  const page = mountMatch()
  expect(page.get('h1').text()).toBe('Match against Bob')
  expect(page.find('[aria-label="Opponent"] [aria-label="Online"]').exists()).toBe(true)

  await page.setProps({ opponent: { username: 'Bob', online: false } })
  expect(page.find('[aria-label="Opponent"] [aria-label="Offline"]').exists()).toBe(true)
})

test('asks before resigning', async () => {
  const page = mountMatch()

  await page.get('[data-test="resign"]').trigger('click')
  expect(HTMLDialogElement.prototype.showModal).toHaveBeenCalledOnce()
  expect(router.post).not.toHaveBeenCalled()

  await page.get('[data-test="confirm-resign"]').trigger('click')
  expect(router.post).toHaveBeenCalledExactlyOnceWith('/matches/7/resignation')
})

test.each([
  ['won', 'Bob resigned. You won.'],
  ['lost', 'You resigned. Bob won.'],
])('shows the result when you %s', (result, text) => {
  const page = mountMatch({ result })

  expect(page.get('[role="status"]').text()).toContain(text)
  expect(page.find('[data-test="resign"]').exists()).toBe(false)
  expect(page.get('a').attributes('href')).toBe('/')
})

test('has ships to place only while the match is open', async () => {
  const page = mountMatch()
  expect(page.text()).toContain('Your ships')

  await page.setProps({ result: 'won' })
  expect(page.text()).not.toContain('Your ships')
})
