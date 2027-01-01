import { mount } from '@vue/test-utils'
import { expect, test } from 'vitest'
import GameGrid from '~/components/GameGrid.vue'
import type { PlacedShip } from '~/lib/fleet'
import { fleet } from '../fleet'

const props = { rows: ['A', 'B'], columns: [1, 2, 3] }

test('shows one cell for each row and column', () => {
  const grid = mount(GameGrid, { props })

  const names = grid.findAll('button').map((cell) => cell.attributes('aria-label'))
  expect(names).toEqual(['A1', 'A2', 'A3', 'B1', 'B2', 'B3'])
})

test('tells its parent which cell was pointed at and chosen', async () => {
  const grid = mount(GameGrid, { props })

  await grid.get('[aria-label="B3"]').trigger('pointerenter')
  await grid.get('[aria-label="B3"]').trigger('click')
  await grid.trigger('pointerleave')

  expect(grid.emitted('point')).toEqual([[{ row: 2, column: 3 }], [null]])
  expect(grid.emitted('choose')).toEqual([[{ row: 2, column: 3 }]])
})

test('draws ships, and adds them to the names of their cells', () => {
  const ships: PlacedShip[] = [{ type: 'cruiser', direction: 'horizontal', row: 2, column: 1 }]
  const grid = mount(GameGrid, { props: { ...props, fleet, ships } })

  expect(grid.findAll('[data-test="placed-cruiser"]')).toHaveLength(1)
  expect(grid.find('[aria-label="A1"]').exists()).toBe(true)
  expect(grid.find('[aria-label="B1, Cruiser"]').exists()).toBe(true)
})

test('moves between cells with the arrow keys, and stops at the edges', async () => {
  const grid = mount(GameGrid, { props, attachTo: document.body })
  const focused = () => document.activeElement?.getAttribute('aria-label')

  grid.get<HTMLElement>('[tabindex="0"]').element.focus()
  expect(focused()).toBe('A1')

  for (const [key, cell] of [
    ['ArrowRight', 'A2'],
    ['ArrowDown', 'B2'],
    ['ArrowDown', 'B2'],
    ['ArrowLeft', 'B1'],
    ['ArrowLeft', 'B1'],
    ['ArrowUp', 'A1'],
  ]) {
    await grid.get(`[aria-label="${focused()}"]`).trigger('keydown', { key })
    expect(focused()).toBe(cell)
  }
  expect(grid.findAll('[tabindex="0"]')).toHaveLength(1)
  grid.unmount()
})

test('shows hits and misses, and does not let those cells be chosen', async () => {
  const ships: PlacedShip[] = [{ type: 'cruiser', direction: 'horizontal', row: 2, column: 1 }]
  const shots = [
    { row: 1, column: 1, number: 1, hit: false },
    { row: 2, column: 1, number: 3, hit: true },
  ]
  const grid = mount(GameGrid, { props: { ...props, fleet, ships, shots } })
  expect(grid.findAll('[data-test="miss"]')).toHaveLength(1)
  expect(grid.findAll('[data-test="hit"]')).toHaveLength(1)
  expect(grid.findAll('[data-test="latest"]')).toHaveLength(1)
  expect(grid.find('[data-test="hit"] [data-test="latest"]').exists()).toBe(true)

  await grid.get('[aria-label="A1, miss"]').trigger('click')
  await grid.get('[aria-label="B1, Cruiser, hit"]').trigger('click')
  await grid.get('[aria-label="A2"]').trigger('click')
  expect(grid.emitted('choose')).toEqual([[{ row: 1, column: 2 }]])
})
