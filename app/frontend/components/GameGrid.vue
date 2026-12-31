<script setup lang="ts">
// A 10×10 grid with ships on it. It reports what the user points at and chooses, and the parent
// decides what that means. The `cell` slot fills one cell.
import { ref, useTemplateRef } from 'vue'
import ShipDrawing from '~/components/ShipDrawing.vue'
import { isOnGrid, sameCell, shipAt, type Cell, type PlacedShip, type ShipType } from '~/lib/fleet'
import { shipDimensions } from '~/lib/ship_dimensions'

const props = withDefaults(
  defineProps<{
    rows: string[]
    columns: number[]
    // The kinds of ship, and those on this grid.
    fleet?: ShipType[]
    ships?: PlacedShip[]
    // The type of the ship being moved, which is drawn faintly.
    held?: string
    // Whether clicking a cell does nothing.
    readonly?: boolean
  }>(),
  { fleet: () => [], ships: () => [], held: undefined },
)

const emit = defineEmits<{
  point: [cell: Cell | null]
  choose: [cell: Cell]
  press: [cell: Cell, event: PointerEvent]
}>()

const grid = useTemplateRef('grid')

// The Tab key stops at the grid once, and the arrow keys move between its cells.
const current = ref<Cell>({ row: 1, column: 1 })

const steps: Record<string, [number, number]> = {
  ArrowUp: [-1, 0],
  ArrowDown: [1, 0],
  ArrowLeft: [0, -1],
  ArrowRight: [0, 1],
}

function move(event: KeyboardEvent) {
  const step = steps[event.key]
  if (!step) return

  event.preventDefault()
  const row = Math.min(Math.max(current.value.row + step[0], 1), props.rows.length)
  const column = Math.min(Math.max(current.value.column + step[1], 1), props.columns.length)
  grid.value?.querySelector<HTMLElement>(`[data-cell="${row}-${column}"]`)?.focus()
}

function focus(cell: Cell) {
  current.value = cell
  emit('point', cell)
}

// The cell at a position in the window, for following a drag.
function cellAt({ x, y }: { x: number; y: number }): Cell | null {
  const area = grid.value!.getBoundingClientRect()
  // The labels fill the first row and column, so they count as 0.
  const row = Math.floor(((y - area.top) / area.height) * (props.rows.length + 1))
  const column = Math.floor(((x - area.left) / area.width) * (props.columns.length + 1))
  const cell = { row, column }
  return isOnGrid(cell, { rows: props.rows.length, columns: props.columns.length }) ? cell : null
}

defineExpose({ cellAt })

function label(cell: Cell) {
  const name = `${props.rows[cell.row - 1]}${props.columns[cell.column - 1]}`
  const ship = shipAt(cell, props.ships, props.fleet)
  return ship ? `${name}, ${typeOf(ship).name}` : name
}

function typeOf(ship: PlacedShip) {
  return props.fleet.find(({ type }) => type === ship.type)!
}

function position(ship: PlacedShip) {
  return {
    left: `${(ship.column - 1) * 2.5}rem`,
    top: `${(ship.row - 1) * 2.5}rem`,
    ...shipDimensions(typeOf(ship), ship.direction),
  }
}
</script>

<template>
  <div
    ref="grid"
    class="relative inline-grid"
    :style="{ gridTemplateColumns: `repeat(${columns.length + 1}, 2.5rem)` }"
    role="group"
    aria-label="Grid"
    @keydown="move"
    @pointerleave="emit('point', null)"
    @focusout="emit('point', null)"
  >
    <span></span>
    <span v-for="column in columns" :key="column" class="grid h-10 place-items-center text-sm">
      {{ column }}
    </span>

    <template v-for="(name, rowIndex) in rows" :key="name">
      <span class="grid size-10 place-items-center text-sm">{{ name }}</span>
      <!-- The contents ignore the pointer. If they changed during a click, the browser would drop it. -->
      <template v-for="(_, columnIndex) in columns" :key="columnIndex">
        <button
          v-for="cell in [{ row: rowIndex + 1, column: columnIndex + 1 }]"
          :key="`${cell.row}-${cell.column}`"
          type="button"
          class="-mt-px -ml-px size-[calc(2.5rem+1px)] *:pointer-events-none border border-base-content/30 outline-base-content focus-visible:z-10 focus-visible:outline-2"
          :class="[
            readonly ? 'cursor-default' : 'cursor-pointer hover:bg-base-200',
            // Otherwise, a finger on a ship would scroll the page instead of dragging.
            !readonly && shipAt(cell, ships, fleet) && 'touch-none',
          ]"
          :aria-label="label(cell)"
          :data-cell="`${cell.row}-${cell.column}`"
          :tabindex="sameCell(cell, current) ? 0 : -1"
          @pointerenter="emit('point', cell)"
          @pointerdown="emit('press', cell, $event)"
          @focus="focus(cell)"
          @click="emit('choose', cell)"
        >
          <slot name="cell" v-bind="cell"></slot>
        </button>
      </template>
    </template>

    <div class="pointer-events-none absolute top-10 left-10">
      <ShipDrawing
        v-for="ship in ships"
        :key="ship.type"
        :ship="typeOf(ship)"
        :direction="ship.direction"
        class="absolute"
        :class="{ 'opacity-40': held === ship.type }"
        :style="position(ship)"
        :data-test="`placed-${ship.type}`"
      />
    </div>
  </div>
</template>
