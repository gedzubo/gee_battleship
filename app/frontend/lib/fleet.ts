// The rules for placing ships. The server checks a finished fleet again, and
// test/fixtures/files/fleets.json keeps the two in agreement.

export type Direction = 'horizontal' | 'vertical'

// Rows and columns count from 1, so B7 is row 2, column 7.
export type Cell = { row: number; column: number }

// A cell that was shot at. Only Rails knows whether it hit. The number counts through the match.
export type Shot = Cell & { number: number; hit: boolean }

// Everything both players know about the shooting. The opponent's ships are only known once sunk.
export type Shooting = {
  yourTurn: boolean
  yourShots: Shot[]
  opponentShots: Shot[]
  sunkByYou: PlacedShip[]
  sunkByOpponent: PlacedShip[]
}

// A kind of ship, as Rails describes it.
export type ShipType = { type: string; name: string; size: number }

// Where a ship is: its leftmost or topmost cell, and which way it runs from there.
export type PlacedShip = Cell & { type: string; direction: Direction }

export type GridSize = { rows: number; columns: number }

export function sameCell(a: Cell, b: Cell) {
  return a.row === b.row && a.column === b.column
}

export function isOnGrid(cell: Cell, grid: GridSize) {
  return cell.row >= 1 && cell.row <= grid.rows && cell.column >= 1 && cell.column <= grid.columns
}

// Every cell the ship covers, including any that are off the grid.
export function cellsOf(ship: PlacedShip, fleet: ShipType[]): Cell[] {
  const size = fleet.find(({ type }) => type === ship.type)?.size ?? 0
  return Array.from({ length: size }, (_, index) =>
    ship.direction === 'horizontal'
      ? { row: ship.row, column: ship.column + index }
      : { row: ship.row + index, column: ship.column },
  )
}

// Ships may touch, but not overlap.
export function fits(ship: PlacedShip, others: PlacedShip[], fleet: ShipType[], grid: GridSize) {
  const taken = others.flatMap((other) => cellsOf(other, fleet))
  return cellsOf(ship, fleet).every(
    (cell) => isOnGrid(cell, grid) && !taken.some((other) => sameCell(cell, other)),
  )
}

export function shipAt(cell: Cell, ships: PlacedShip[], fleet: ShipType[]) {
  return ships.find((ship) => cellsOf(ship, fleet).some((other) => sameCell(cell, other)))
}

export function isValidFleet(ships: PlacedShip[], fleet: ShipType[], grid: GridSize) {
  return (
    ships.length === fleet.length &&
    fleet.every(({ type }) => ships.some((ship) => ship.type === type)) &&
    ships.every((ship, index) => fits(ship, ships.slice(index + 1), fleet, grid))
  )
}

// Every position where a ship fits is equally likely. Each ship sees the ones placed before it.
export function randomFleet(fleet: ShipType[], grid: GridSize): PlacedShip[] {
  return fleet.reduce<PlacedShip[]>((ships, { type }) => {
    const positions = allPositions(type, grid).filter((ship) => fits(ship, ships, fleet, grid))
    const ship = positions[Math.floor(Math.random() * positions.length)]
    if (!ship) throw new Error(`There is no room for the ${type}`)
    return [...ships, ship]
  }, [])
}

function allPositions(type: string, grid: GridSize): PlacedShip[] {
  const directions: Direction[] = ['horizontal', 'vertical']
  return directions.flatMap((direction) =>
    Array.from({ length: grid.rows * grid.columns }, (_, index) => ({
      type,
      direction,
      row: Math.floor(index / grid.columns) + 1,
      column: (index % grid.columns) + 1,
    })),
  )
}
