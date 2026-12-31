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
      placement: { ready: false, opponentReady: false, ships: [] },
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

test.each([
  [false, false, 'Place your ships, then press Ready.'],
  [false, true, 'Bob is ready and waiting for you.'],
  [true, false, 'Your fleet is locked. Waiting for Bob to get ready.'],
  [true, true, "Both fleets are ready. Shooting isn't possible yet."],
])('says who is ready: you %s, opponent %s', (ready, opponentReady, text) => {
  const page = mountMatch({ placement: { ready, opponentReady, ships: [] } })

  expect(page.get('[role="status"]').text()).toBe(text)
  expect(page.get('[aria-label="Opponent"]').text().includes('Ready')).toBe(opponentReady)
  expect(page.text().includes('Your ships')).toBe(!ready)
})

test('sends the fleet, and shows why it was refused', async () => {
  const page = mountMatch()
  await page.get('[data-test="random"]').trigger('click')
  await page.get('[data-test="ready"]').trigger('click')

  const [url, data, options] = vi.mocked(router.post).mock.calls[0]!
  expect(url).toBe('/matches/7/fleet')
  expect(data).toMatchObject({ ships: [{ type: 'destroyer' }] })

  options!.onError!({ fleet: 'Not allowed.' })
  await page.vm.$nextTick()
  expect(page.get('[role="alert"]').text()).toBe('Not allowed.')
  expect(page.find('[data-test="placed-destroyer"]').exists()).toBe(true)
})
