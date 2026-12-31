import { mount } from '@vue/test-utils'
import { expect, test } from 'vitest'
import GameGrid from '~/components/GameGrid.vue'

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

test('adds what a cell holds to its name', () => {
  const describe = ({ row }: { row: number }) => (row === 2 ? 'Cruiser' : undefined)
  const grid = mount(GameGrid, { props: { ...props, describe } })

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
