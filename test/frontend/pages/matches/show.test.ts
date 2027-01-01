import { router } from '@inertiajs/vue3'
import { mount } from '@vue/test-utils'
import { beforeEach, expect, test, vi } from 'vitest'
import Show from '~/pages/matches/show.vue'

// These only work inside a running Inertia app.
vi.mock('@inertiajs/vue3', () => ({
  Head: { props: ['title'], template: '<i data-test="title">{{ title }}</i>' },
  router: { post: vi.fn() },
}))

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
      placement: { ready: false, opponentReady: false, ships: [], opponentShips: [] },
      shooting: null,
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

test('shows the result, and the way back to the lobby', () => {
  const page = mountMatch({ result: { won: true, endedBy: 'resignation' } })

  expect(page.get('[role="status"]').text()).toContain('You won!')
  expect(page.find('[data-test="resign"]').exists()).toBe(false)
  expect(page.get('a').attributes('href')).toBe('/')
})

test("says in the browser tab's title when it is your turn", async () => {
  const shooting = { ...noShots, yourTurn: true }
  const page = mountMatch({ placement: locked, shooting })
  expect(page.get('[data-test="title"]').text()).toBe('Your turn – Match against Bob')

  await page.setProps({ shooting: { ...noShots, yourTurn: false } })
  expect(page.get('[data-test="title"]').text()).toBe('Match against Bob')
})

test('has ships to place only while the match is open', async () => {
  const page = mountMatch()
  expect(page.text()).toContain('Your ships')

  await page.setProps({ result: { won: true, endedBy: 'resignation' } })
  expect(page.text()).not.toContain('Your ships')
})

test.each([
  [false, false],
  [false, true],
  [true, false],
])('has ships to place until you are ready: you %s, opponent %s', (ready, opponentReady) => {
  const page = mountMatch({ placement: { ready, opponentReady, ships: [], opponentShips: [] } })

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

const noShots = { yourShots: [], opponentShots: [], sunkByYou: [], sunkByOpponent: [] }
const ownShips = [{ type: 'destroyer', row: 2, column: 1, direction: 'horizontal' }]
const locked = { ready: true, opponentReady: true, ships: ownShips, opponentShips: [] }

test('shoots at a cell, and waits for the answer before shooting again', async () => {
  const shooting = { ...noShots, yourTurn: true }
  const page = mountMatch({ placement: locked, shooting })
  expect(page.find('[data-test="status-shoot"]').exists()).toBe(true)

  const grid = page.get('[aria-label="Bob\'s grid"]')
  await grid.get('[aria-label="B1"]').trigger('click')
  await grid.get('[aria-label="A1"]').trigger('click')
  expect(router.post).toHaveBeenCalledOnce()
  const [url, data, options] = vi.mocked(router.post).mock.calls[0]!
  expect(url).toBe('/matches/7/shots')
  expect(data).toEqual({ shot: { row: 2, column: 1 } })

  options!.onError!({ shot: 'Not allowed.' })
  options!.onFinish!({} as never)
  await page.vm.$nextTick()
  expect(page.get('[role="alert"]').text()).toBe('Not allowed.')
  await grid.get('[aria-label="A1"]').trigger('click')
  expect(router.post).toHaveBeenCalledTimes(2)
})

test.each([
  ['the opponent has the turn', { yourTurn: false }, null],
  ['the match is over', { yourTurn: true }, { won: true, endedBy: 'sunk_fleet' }],
])('does not shoot when %s', async (_, turn, result) => {
  const shooting = { ...noShots, ...turn }
  const page = mountMatch({ placement: locked, shooting, result })

  await page.get('[aria-label="Bob\'s grid"] [aria-label="A1"]').trigger('click')
  expect(router.post).not.toHaveBeenCalled()
})

test('shows the shots on both grids', () => {
  const shooting = {
    ...noShots,
    yourTurn: false,
    yourShots: [{ row: 1, column: 2, number: 2, hit: true }],
    opponentShots: [{ row: 1, column: 2, number: 2, hit: false }],
  }
  const page = mountMatch({ placement: locked, shooting })

  expect(page.find('[data-test="status-wait"]').exists()).toBe(true)
  expect(page.find('[aria-label="Bob\'s grid"] [aria-label="A2, hit"]').exists()).toBe(true)
  expect(page.find('[aria-label="Your grid"] [aria-label="A2, miss"]').exists()).toBe(true)
})

test("draws a sunk ship on the opponent's grid, and crosses it off the list", () => {
  const shooting = {
    ...noShots,
    yourTurn: false,
    yourShots: [
      { row: 1, column: 1, number: 1, hit: true },
      { row: 1, column: 2, number: 2, hit: true },
    ],
    sunkByYou: [{ type: 'destroyer', row: 1, column: 1, direction: 'horizontal' }],
  }
  const page = mountMatch({ placement: locked, shooting })

  const grid = page.get('[aria-label="Bob\'s grid"]')
  expect(grid.find('[data-test="placed-destroyer"]').exists()).toBe(true)
  expect(grid.find('[aria-label="A2, Destroyer, sunk"]').exists()).toBe(true)
  const lists = page.findAll('[data-test="left-destroyer"]')
  expect(lists.map((ship) => ship.text())).toEqual(['Destroyer (2), sunk', 'Destroyer (2)'])
  expect(page.text()).toContain('Ships left: 0 of 1')
})

test('reveals a fleet that was locked before the match ended during placement', () => {
  const opponentShips = [{ type: 'destroyer', row: 1, column: 1, direction: 'horizontal' }]
  const page = mountMatch({
    placement: { ready: false, opponentReady: true, ships: [], opponentShips },
    result: { won: false, endedBy: 'resignation' },
  })

  const grid = page.get('[aria-label="Bob\'s grid"]')
  expect(grid.find('[data-test="placed-destroyer"]').exists()).toBe(true)
  expect(page.find('[aria-label="Your grid"]').exists()).toBe(false)
})

test('drops the message about a refused shot once it is your turn again', async () => {
  const page = mountMatch({ placement: locked, shooting: { ...noShots, yourTurn: true } })
  await page.get('[aria-label="Bob\'s grid"] [aria-label="A1"]').trigger('click')
  const options = vi.mocked(router.post).mock.calls[0]![2]!

  // Another tab had already used the turn.
  await page.setProps({ shooting: { ...noShots, yourTurn: false } })
  options.onError!({ shot: 'Not your turn.' })
  options.onFinish!({} as never)
  await page.vm.$nextTick()
  expect(page.find('[role="alert"]').exists()).toBe(true)

  await page.setProps({ shooting: { ...noShots, yourTurn: true } })
  expect(page.find('[role="alert"]').exists()).toBe(false)
})
