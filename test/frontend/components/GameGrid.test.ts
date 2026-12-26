import { mount } from '@vue/test-utils'
import { expect, test } from 'vitest'
import GameGrid from '~/components/GameGrid.vue'

const rows = ['A', 'B']
const columns = [1, 2, 3]

test('shows one cell for each row and column', () => {
  const grid = mount(GameGrid, { props: { rows, columns } })

  const names = grid.findAll('button').map((cell) => cell.attributes('aria-label'))
  expect(names).toEqual(['A1', 'A2', 'A3', 'B1', 'B2', 'B3'])
})

test('selects one cell at a time', async () => {
  const grid = mount(GameGrid, { props: { rows, columns } })

  await grid.get('[aria-label="A1"]').trigger('click')
  await grid.get('[aria-label="B2"]').trigger('click')

  const selected = grid.findAll('[aria-pressed="true"]')
  expect(selected.map((cell) => cell.attributes('aria-label'))).toEqual(['B2'])
})

test('tells its parent which cell was selected', async () => {
  const grid = mount(GameGrid, { props: { rows, columns } })

  await grid.get('[aria-label="B3"]').trigger('click')

  expect(grid.emitted('update:modelValue')).toEqual([['B3']])
})
