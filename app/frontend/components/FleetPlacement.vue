<script setup lang="ts">
// The player's grid and ship tray, before their fleet is locked.
import { computed, onMounted, onUnmounted } from 'vue'
import GameGrid from '~/components/GameGrid.vue'
import ShipDrawing from '~/components/ShipDrawing.vue'
import ShipTray from '~/components/ShipTray.vue'
import { usePlacement } from '~/composables/usePlacement'
import { sameCell, type Cell, type PlacedShip, type ShipType } from '~/lib/fleet'

const props = defineProps<{ rows: string[]; columns: number[]; fleet: ShipType[] }>()

const placement = usePlacement(props.fleet, {
  rows: props.rows.length,
  columns: props.columns.length,
})
const { ships, held, heldType, preview, isComplete } = placement

const hint = computed(() => {
  if (!heldType.value || !held.value) {
    return isComplete.value
      ? 'All ships are placed. Click one to move it.'
      : 'Click a ship, then a cell on the grid.'
  }

  const { name } = heldType.value
  if (preview.value && !preview.value.fits) return `The ${name} doesn't fit there.`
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
  return preview.value?.cells.some((other) => sameCell(cell, other))
}

function position(ship: PlacedShip) {
  const { size } = typeOf(ship)
  const horizontal = ship.direction === 'horizontal'
  return {
    left: `${(ship.column - 1) * 2.5}rem`,
    top: `${(ship.row - 1) * 2.5}rem`,
    width: `${(horizontal ? size : 1) * 2.5}rem`,
    height: `${(horizontal ? 1 : size) * 2.5}rem`,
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
  <div class="flex flex-wrap items-start gap-8">
    <GameGrid
      :rows="rows"
      :columns="columns"
      :describe="describe"
      @point="placement.pointAt"
      @choose="placement.choose"
    >
      <template #cell="cell">
        <span
          v-if="isPreviewed(cell)"
          class="grid size-full place-items-center"
          :class="
            preview?.fits
              ? 'bg-base-content/25'
              : 'outline-2 -outline-offset-4 outline-base-content outline-dashed'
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
      :fleet="fleet"
      :placed="ships.map(({ type }) => type)"
      :held="held?.type ?? null"
      :hint="hint"
      @pick="pick"
      @rotate="placement.rotate"
      @remove="placement.remove"
    />
  </div>
</template>
