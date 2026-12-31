import { expect, test } from 'vitest'
import { isValidFleet, type PlacedShip } from '~/lib/fleet'
import examples from '../../fixtures/files/fleets.json'
import { fleet, gridSize } from '../fleet'

test.each(examples)('$name: $valid', ({ ships, valid }) => {
  expect(isValidFleet(ships as PlacedShip[], fleet, gridSize)).toBe(valid)
})
