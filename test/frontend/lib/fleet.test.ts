import { expect, test } from 'vitest'
import { isValidFleet, randomFleet, type PlacedShip } from '~/lib/fleet'
import examples from '../../fixtures/files/fleets.json'
import { fleet, gridSize } from '../fleet'

test.each(examples)('$name: $valid', ({ ships, valid }) => {
  expect(isValidFleet(ships as PlacedShip[], fleet, gridSize)).toBe(valid)
})

test('makes random fleets that follow the rules and differ', () => {
  const fleets = Array.from({ length: 500 }, () => randomFleet(fleet, gridSize))

  expect(fleets.filter((ships) => !isValidFleet(ships, fleet, gridSize))).toEqual([])
  expect(new Set(fleets.map((ships) => JSON.stringify(ships))).size).toBeGreaterThan(450)
  expect(new Set(fleets.flat().map(({ direction }) => direction)).size).toBe(2)
})
