import { computed, ref } from 'vue'
import {
  cellsOf,
  fits,
  isOnGrid,
  isValidFleet,
  randomFleet,
  sameCell,
  shipAt,
  type Cell,
  type Direction,
  type GridSize,
  type PlacedShip,
  type ShipType,
} from '~/lib/fleet'

// The ship being placed or moved. `grabbed` counts the cells from the ship's first
// cell to the one under the pointer, which stays there while the ship turns.
type HeldShip = { type: string; direction: Direction; grabbed: number; dragging: boolean }

// The state of a fleet while its player arranges it. Only the refs are stored.
// Vue works out the rest from them, so the two can't disagree.
export function usePlacement(fleet: ShipType[], grid: GridSize) {
  const ships = ref<PlacedShip[]>([])
  const held = ref<HeldShip | null>(null)
  const pointedAt = ref<Cell | null>(null)
  const lastDirection = ref<Direction>('horizontal')

  const heldType = computed(() => fleet.find(({ type }) => type === held.value?.type) ?? null)
  const isComplete = computed(() => isValidFleet(ships.value, fleet, grid))

  // Where the held ship was grabbed, if it is already on the grid.
  const home = computed(() => {
    const ship = held.value && placed(held.value.type)
    return ship && held.value ? cellsOf(ship, fleet)[held.value.grabbed]! : null
  })

  // Where the held ship would go if it were put down now.
  const candidate = computed<PlacedShip | null>(() => {
    if (!held.value || !pointedAt.value) return null

    const { type, direction, grabbed } = held.value
    const { row, column } = pointedAt.value
    return direction === 'horizontal'
      ? { type, direction, row, column: column - grabbed }
      : { type, direction, row: row - grabbed, column }
  })

  const preview = computed(() => {
    const ship = candidate.value
    if (!ship) return null

    const others = ships.value.filter(({ type }) => type !== ship.type)
    return {
      cells: cellsOf(ship, fleet).filter((cell) => isOnGrid(cell, grid)),
      fits: fits(ship, others, fleet, grid),
    }
  })

  function placed(type: string) {
    return ships.value.find((ship) => ship.type === type)
  }

  function pickUp(
    type: string,
    { grabbed = 0, direction = lastDirection.value, dragging = false } = {},
  ) {
    held.value = { type, direction: placed(type)?.direction ?? direction, grabbed, dragging }
    pointedAt.value = home.value
  }

  // When the pointer leaves the grid, a ship being dragged is nowhere, and drops nowhere.
  // Otherwise, a placed ship is shown back where it was, without any turn made on the way.
  function pointAt(cell: Cell | null) {
    if (!held.value) return

    if (cell || held.value.dragging) {
      pointedAt.value = cell
    } else {
      held.value.direction = placed(held.value.type)?.direction ?? held.value.direction
      pointedAt.value = home.value
    }
  }

  function putDown() {
    if (!candidate.value || !preview.value?.fits) return false

    const ship = candidate.value
    ships.value = [...ships.value.filter(({ type }) => type !== ship.type), ship]
    return true
  }

  function pickUpAt(cell: Cell, { dragging = false } = {}) {
    const ship = shipAt(cell, ships.value, fleet)
    if (!ship) return

    const grabbed = cellsOf(ship, fleet).findIndex((other) => sameCell(cell, other))
    pickUp(ship.type, { grabbed, dragging })
  }

  // Puts down the held ship, or picks up the one in this cell.
  function choose(cell: Cell) {
    if (!held.value) return pickUpAt(cell)

    pointAt(cell)
    if (putDown()) release()
  }

  // Ends a drag. A ship that doesn't fit returns to where it came from.
  function drop() {
    putDown()
    release()
  }

  // A ship that is being dragged only turns for good once it is dropped.
  function rotate() {
    if (!held.value) return

    held.value.direction = held.value.direction === 'horizontal' ? 'vertical' : 'horizontal'
    lastDirection.value = held.value.direction
    // Otherwise, a placed ship that hasn't been moved turns on the spot, if there is room.
    if (held.value.dragging) return
    if (home.value && pointedAt.value && sameCell(home.value, pointedAt.value)) putDown()
  }

  function release() {
    held.value = null
    pointedAt.value = null
  }

  function remove() {
    ships.value = ships.value.filter(({ type }) => type !== held.value?.type)
    release()
  }

  // Replaces any ships already on the grid.
  function placeAtRandom() {
    ships.value = randomFleet(fleet, grid)
    release()
  }

  return {
    ships,
    held,
    heldType,
    preview,
    isComplete,
    placed,
    pickUp,
    pickUpAt,
    pointAt,
    choose,
    drop,
    rotate,
    release,
    remove,
    placeAtRandom,
  }
}
