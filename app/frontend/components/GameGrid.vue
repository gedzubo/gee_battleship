<script setup lang="ts">
// A 10×10 grid. It reports what the user points at and chooses, and the parent decides what that
// means. The `cell` slot fills one cell. The default slot lies over the whole grid, for ships.
import { ref, useTemplateRef } from 'vue'
import { sameCell, type Cell } from '~/lib/fleet'

const props = defineProps<{
  rows: string[]
  columns: number[]
  // What a cell holds, for screen readers.
  describe?: (cell: Cell) => string | undefined
}>()

const emit = defineEmits<{ point: [cell: Cell | null]; choose: [cell: Cell] }>()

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

function label(cell: Cell) {
  const name = `${props.rows[cell.row - 1]}${props.columns[cell.column - 1]}`
  const description = props.describe?.(cell)
  return description ? `${name}, ${description}` : name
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
          class="-mt-px -ml-px size-[calc(2.5rem+1px)] *:pointer-events-none cursor-pointer border border-base-content/30 hover:bg-base-200 focus-visible:z-10 focus-visible:outline-2"
          :aria-label="label(cell)"
          :data-cell="`${cell.row}-${cell.column}`"
          :tabindex="sameCell(cell, current) ? 0 : -1"
          @pointerenter="emit('point', cell)"
          @focus="focus(cell)"
          @click="emit('choose', cell)"
        >
          <slot name="cell" v-bind="cell"></slot>
        </button>
      </template>
    </template>

    <div class="pointer-events-none absolute top-10 left-10">
      <slot></slot>
    </div>
  </div>
</template>
