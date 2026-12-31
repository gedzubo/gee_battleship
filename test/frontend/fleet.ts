import type { ShipType } from '~/lib/fleet'

// The same as Rails sends to the match page.
export const fleet: ShipType[] = [
  { type: 'carrier', name: 'Carrier', size: 5 },
  { type: 'battleship', name: 'Battleship', size: 4 },
  { type: 'cruiser', name: 'Cruiser', size: 3 },
  { type: 'submarine', name: 'Submarine', size: 3 },
  { type: 'destroyer', name: 'Destroyer', size: 2 },
]

export const gridSize = { rows: 10, columns: 10 }
