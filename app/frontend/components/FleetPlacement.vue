<script setup lang="ts">
// The player's grid and ship tray, before their fleet is locked.
import { computed, onMounted, onUnmounted, ref, useTemplateRef } from 'vue'
import GameGrid from '~/components/GameGrid.vue'
import ShipDrawing from '~/components/ShipDrawing.vue'
import ShipTray from '~/components/ShipTray.vue'
import { useDrag, type Point } from '~/composables/useDrag'
import { usePlacement } from '~/composables/usePlacement'
import { sameCell, type Cell, type Direction, type PlacedShip, type ShipType } from '~/lib/fleet'

const props = defineProps<{ rows: string[]; columns: number[]; fleet: ShipType[] }>()

const placement = usePlacement(props.fleet, {
  rows: props.rows.length,
  columns: props.columns.length,
})
const { ships, held, heldType, preview, isComplete } = placement

const grid = useTemplateRef('grid')
const tray = useTemplateRef('tray')
const overTray = ref(false)

const { pointer, start } = useDrag({
  move(point) {
    placement.pointAt(grid.value!.cellAt(point))
    overTray.value = tray.value!.contains(point)
  },
  drop(point) {
    if (tray.value!.contains(point)) placement.remove()
    else placement.drop()
  },
  cancel: placement.release,
})

function pressTray(type: string, grabbed: number, event: PointerEvent) {
  // The tray draws ships horizontally, so that is how they are dragged out of it.
  start(event, () => placement.pickUp(type, grabbed, 'horizontal'))
}

function pressGrid(cell: Cell, event: PointerEvent) {
  if (placement.shipAt(cell)) start(event, () => placement.pickUpAt(cell))
}

// A drag follows the pointer by itself, and covers the grid.
function pointAt(cell: Cell | null) {
  if (!pointer.value) placement.pointAt(cell)
}

const doesNotFit = computed(() => {
  const overGrid = !(pointer.value && overTray.value)
  return overGrid && preview.value?.fits === false
})

const hint = computed(() => {
  if (!heldType.value || !held.value) {
    return isComplete.value
      ? 'All ships are placed. Drag or click one to move it.'
      : 'Drag your ships onto the grid, or click a ship and then a cell.'
  }

  const { name } = heldType.value
  if (pointer.value && overTray.value) {
    return placement.placed(held.value.type)
      ? `Drop the ${name} here to take it off the grid.`
      : `Drag the ${name} onto the grid.`
  }
  if (doesNotFit.value) return `The ${name} doesn't fit there.`
  if (pointer.value) return `Drop the ${name} on the grid. Press R to rotate it.`
  if (placement.placed(held.value.type)) return `Click where to move the ${name}.`
  return `Click a cell for the ${name}. It is ${held.value.direction}.`
})

function pick(type: string) {
  if (held.value?.type === type) placement.release()
  else placement.pickUp(type)
}

function typeOf(ship: PlacedShip) {
  return props.fleet.find(({ type }) => type === ship.type)!
}

function describe(cell: Cell) {
  const ship = placement.shipAt(cell)
  return ship && typeOf(ship).name
}

function isPreviewed(cell: Cell) {
  if (pointer.value && overTray.value) return false
  return preview.value?.cells.some((other) => sameCell(cell, other))
}

function dimensions({ size }: ShipType, direction: Direction) {
  const horizontal = direction === 'horizontal'
  return {
    width: `${(horizontal ? size : 1) * 2.5}rem`,
    height: `${(horizontal ? 1 : size) * 2.5}rem`,
  }
}

function position(ship: PlacedShip) {
  return {
    left: `${(ship.column - 1) * 2.5}rem`,
    top: `${(ship.row - 1) * 2.5}rem`,
    ...dimensions(typeOf(ship), ship.direction),
  }
}

// Keeps the middle of the grabbed cell under the pointer.
function draggedPosition({ x, y }: Point) {
  const { direction, grabbed } = held.value!
  const before = `${(grabbed + 0.5) * 2.5}rem`
  const horizontal = direction === 'horizontal'
  return {
    left: `calc(${x}px - ${horizontal ? before : '1.25rem'})`,
    top: `calc(${y}px - ${horizontal ? '1.25rem' : before})`,
    ...dimensions(heldType.value!, direction),
  }
}

// The keys work wherever the focus is, except in an open dialog.
function onKeydown(event: KeyboardEvent) {
  if (event.repeat || event.ctrlKey || event.metaKey || event.altKey) return
  if (document.querySelector('dialog[open]')) return

  if (event.key.toLowerCase() === 'r') placement.rotate({ dragging: pointer.value !== null })
  if (event.key === 'Escape') placement.release()
}

onMounted(() => window.addEventListener('keydown', onKeydown))
onUnmounted(() => window.removeEventListener('keydown', onKeydown))
</script>

<template>
  <div class="flex flex-wrap items-start gap-8 select-none">
    <GameGrid
      ref="grid"
      :rows="rows"
      :columns="columns"
      :describe="describe"
      @point="pointAt"
      @choose="placement.choose"
      @press="pressGrid"
    >
      <template #cell="cell">
        <span
          v-if="isPreviewed(cell)"
          class="grid size-full place-items-center"
          :class="
            preview?.fits
              ? 'bg-base-content/25'
              : 'bg-red-600/20 text-red-700 outline-2 -outline-offset-4 outline-red-700 outline-dashed'
          "
          :data-test="preview?.fits ? 'fits' : 'does-not-fit'"
        >
          <span v-if="!preview?.fits" class="icon-[lucide--x] size-5" aria-hidden="true"></span>
        </span>
      </template>

      <ShipDrawing
        v-for="ship in ships"
        :key="ship.type"
        :ship="typeOf(ship)"
        :direction="ship.direction"
        class="absolute"
        :class="{ 'opacity-40': held?.type === ship.type }"
        :style="position(ship)"
        :data-test="`placed-${ship.type}`"
      />
    </GameGrid>

    <ShipTray
      ref="tray"
      :fleet="fleet"
      :placed="ships.map(({ type }) => type)"
      :held="held?.type ?? null"
      :hint="hint"
      :warning="doesNotFit"
      @pick="pick"
      @press="pressTray"
      @rotate="placement.rotate()"
      @remove="placement.remove"
      @random="placement.placeAtRandom"
    />

    <!-- Covers the page during a drag, so that nothing else reacts to the pointer. -->
    <div v-if="pointer" class="fixed inset-0 z-50 cursor-grabbing" data-test="drag">
      <ShipDrawing
        v-if="held && heldType"
        :ship="heldType"
        :direction="held.direction"
        class="absolute opacity-80"
        :style="draggedPosition(pointer)"
      />
    </div>
  </div>
</template>
