import type { Direction, ShipType } from '~/lib/fleet'

// The space a ship takes up on the grid, whose cells are 2.5rem wide.
export function shipDimensions({ size }: ShipType, direction: Direction) {
  const length = `${size * 2.5}rem`
  return direction === 'horizontal'
    ? { width: length, height: '2.5rem' }
    : { width: '2.5rem', height: length }
}
