<script setup lang="ts">
// The player's grid and ship tray, before their fleet is locked.
import { computed, onMounted, onUnmounted, ref, useTemplateRef } from 'vue'
import GameGrid from '~/components/GameGrid.vue'
import ShipDrawing from '~/components/ShipDrawing.vue'
import ShipTray from '~/components/ShipTray.vue'
import { useDrag, type Point } from '~/composables/useDrag'
import { usePlacement } from '~/composables/usePlacement'
import { sameCell, shipAt, type Cell, type PlacedShip, type ShipType } from '~/lib/fleet'
import { shipDimensions } from '~/lib/ship_dimensions'

const props = defineProps<{
  rows: string[]
  columns: number[]
  fleet: ShipType[]
  // While the fleet is being sent.
  sending: boolean
}>()

const emit = defineEmits<{ ready: [ships: PlacedShip[]] }>()

const placement = usePlacement(props.fleet, {
  rows: props.rows.length,
  columns: props.columns.length,
})
const { ships, held, heldType, preview, isComplete } = placement

const grid = useTemplateRef('grid')
const tray = useTemplateRef('tray')
const overTray = ref(false)
// Whether the drag has been anywhere but the tray.
const leftTray = ref(false)

const { pointer, start } = useDrag({
  move(point) {
    placement.pointAt(grid.value!.cellAt(point))
    overTray.value = tray.value!.contains(point)
    if (!overTray.value) leftTray.value = true
  },
  drop() {
    if (!overTray.value) placement.drop()
    else if (leftTray.value) placement.remove()
    // An unsteady click on a ship in the tray.
    else if (held.value) placement.pickUp(held.value.type)
  },
  cancel: placement.release,
})

function pressTray(type: string, grabbed: number, event: PointerEvent) {
  // The tray draws ships horizontally, so that is how they are dragged out of it.
  start(event, () => {
    leftTray.value = false
    placement.pickUp(type, { grabbed, direction: 'horizontal', dragging: true })
  })
}

function pressGrid(cell: Cell, event: PointerEvent) {
  if (!shipAt(cell, ships.value, props.fleet)) return

  start(event, () => {
    leftTray.value = true
    placement.pickUpAt(cell, { dragging: true })
  })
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
    return placement.placed(held.value.type) && leftTray.value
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

function isPreviewed(cell: Cell) {
  if (pointer.value && overTray.value) return false
  return preview.value?.cells.some((other) => sameCell(cell, other))
}

// Keeps the middle of the grabbed cell under the pointer.
function draggedPosition({ x, y }: Point) {
  const { direction, grabbed } = held.value!
  const before = `${(grabbed + 0.5) * 2.5}rem`
  const horizontal = direction === 'horizontal'
  return {
    left: `calc(${x}px - ${horizontal ? before : '1.25rem'})`,
    top: `calc(${y}px - ${horizontal ? '1.25rem' : before})`,
    ...shipDimensions(heldType.value!, direction),
  }
}

// The keys work wherever the focus is, except in an open dialog.
function onKeydown(event: KeyboardEvent) {
  if (event.repeat || event.ctrlKey || event.metaKey || event.altKey) return
  if (document.querySelector('dialog[open]')) return

  if (event.key.toLowerCase() === 'r') placement.rotate()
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
      :ships="ships"
      :fleet="fleet"
      :held="held?.type"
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
    </GameGrid>

    <ShipTray
      ref="tray"
      :fleet="fleet"
      :placed="ships.map(({ type }) => type)"
      :held="held?.type ?? null"
      :hint="hint"
      :warning="doesNotFit"
      :can-get-ready="isComplete && !sending"
      @pick="pick"
      @press="pressTray"
      @rotate="placement.rotate()"
      @remove="placement.remove"
      @random="placement.placeAtRandom"
      @ready="emit('ready', ships)"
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
