import { expect, test } from 'vitest'
import { usePlacement } from '~/composables/usePlacement'
import { fleet, gridSize } from '../fleet'

const at = (row: number, column: number) => ({ row, column })

function placeCruiser(row: number, column: number) {
  const placement = usePlacement(fleet, gridSize)
  placement.pickUp('cruiser')
  placement.choose(at(row, column))
  return placement
}

test('places a ship and lets go of it', () => {
  const { ships, held } = placeCruiser(2, 3)

  expect(ships.value).toEqual([{ type: 'cruiser', direction: 'horizontal', row: 2, column: 3 }])
  expect(held.value).toBeNull()
})

test('previews the cells on the grid, and keeps hold of a ship that does not fit', () => {
  const placement = usePlacement(fleet, gridSize)
  placement.pickUp('cruiser')
  placement.pointAt(at(1, 9))
  expect(placement.preview.value).toEqual({ cells: [at(1, 9), at(1, 10)], fits: false })

  placement.choose(at(1, 9))
  expect(placement.ships.value).toEqual([])
  expect(placement.held.value?.type).toBe('cruiser')
})

test('refuses a cell that another ship covers', () => {
  const placement = placeCruiser(2, 3)
  placement.pickUp('destroyer')
  placement.choose(at(2, 5))

  expect(placement.placed('destroyer')).toBeUndefined()
})

test('moves a ship by the cell it was grabbed by, even over its old position', () => {
  const placement = placeCruiser(2, 3)
  placement.choose(at(2, 5))
  placement.choose(at(2, 6))

  expect(placement.ships.value).toMatchObject([{ row: 2, column: 4 }])
})

test('turns a placed ship on the spot, around the grabbed cell', () => {
  const placement = placeCruiser(2, 3)
  placement.choose(at(2, 4))
  placement.rotate()

  expect(placement.ships.value).toMatchObject([{ direction: 'vertical', row: 1, column: 4 }])
})

test('leaves a placed ship alone when there is no room to turn', () => {
  const placement = placeCruiser(10, 3)
  placement.choose(at(10, 3))
  placement.rotate()
  expect(placement.preview.value?.fits).toBe(false)

  placement.release()
  expect(placement.ships.value).toMatchObject([{ direction: 'horizontal', row: 10, column: 3 }])
})

test('shows a placed ship back in its place when the pointer leaves the grid', () => {
  const placement = placeCruiser(2, 3)
  placement.choose(at(2, 3))
  placement.pointAt(at(7, 7))
  placement.pointAt(null)

  expect(placement.preview.value?.cells).toEqual([at(2, 3), at(2, 4), at(2, 5)])
})

test('takes a ship off the grid', () => {
  const placement = placeCruiser(2, 3)
  placement.pickUp('cruiser')
  placement.remove()

  expect(placement.ships.value).toEqual([])
  expect(placement.held.value).toBeNull()
})

test('is complete once every ship is placed', () => {
  const placement = usePlacement(fleet, gridSize)
  fleet.forEach(({ type }, index) => {
    expect(placement.isComplete.value).toBe(false)
    placement.pickUp(type)
    placement.choose(at(index + 1, 1))
  })

  expect(placement.isComplete.value).toBe(true)
})

test('returns a dropped ship that does not fit, even after turning it', () => {
  const placement = placeCruiser(2, 3)
  placement.pickUpAt(at(2, 3), { dragging: true })
  placement.rotate()
  placement.pointAt(at(10, 10))
  placement.drop()

  expect(placement.ships.value).toMatchObject([{ direction: 'horizontal', row: 2, column: 3 }])
  expect(placement.held.value).toBeNull()
})

test('forgets a turn that was not put down when the pointer leaves the grid', () => {
  const placement = placeCruiser(2, 3)
  placement.choose(at(2, 3))
  placement.pointAt(at(7, 7))
  placement.rotate()
  placement.pointAt(null)

  expect(placement.preview.value?.cells).toEqual([at(2, 3), at(2, 4), at(2, 5)])
})
