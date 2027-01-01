<script setup lang="ts">
// The opponent's grid, to shoot at, and the player's own. A match that ended during placement
// only has the grids whose fleets were locked.
import { computed, ref } from 'vue'
import GameGrid from '~/components/GameGrid.vue'
import ShipsLeft from '~/components/ShipsLeft.vue'
import { sameCell, type Cell, type PlacedShip, type Shooting, type ShipType } from '~/lib/fleet'

const props = defineProps<{
  rows: string[]
  columns: number[]
  fleet: ShipType[]
  ships: PlacedShip[]
  // Empty until the match is over.
  opponentShips: PlacedShip[]
  // Null if the match ended before shooting started.
  shooting: Shooting | null
  isOver: boolean
  opponent: string
  canShoot: boolean
  // The cell just shot at, until Rails answers.
  pending: Cell | null
}>()

const emit = defineEmits<{ shoot: [cell: Cell] }>()

const pointedAt = ref<Cell | null>(null)

const selected = computed(() => {
  if (props.pending) return props.pending
  const cell = pointedAt.value
  if (!cell || !props.canShoot) return null
  return props.shooting?.yourShots.some((shot) => sameCell(shot, cell)) ? null : cell
})
</script>

<template>
  <div class="space-y-8">
    <section v-if="shooting || opponentShips.length">
      <h2 class="text-xl font-bold">{{ opponent }}'s grid</h2>
      <GameGrid
        :rows="rows"
        :columns="columns"
        :fleet="fleet"
        :ships="isOver ? opponentShips : shooting?.sunkByYou"
        :sunk="shooting?.sunkByYou"
        :shots="shooting?.yourShots"
        :selected="selected"
        :readonly="!canShoot"
        :label="`${opponent}'s grid`"
        class="mt-2 transition-opacity"
        :class="{ 'opacity-50': !canShoot && !pending && !isOver }"
        @point="pointedAt = $event"
        @choose="emit('shoot', $event)"
      />
      <ShipsLeft v-if="shooting" :fleet="fleet" :sunk="shooting.sunkByYou" class="mt-3" />
    </section>

    <section v-if="ships.length">
      <h2 class="text-xl font-bold">Your grid</h2>
      <GameGrid
        :rows="rows"
        :columns="columns"
        :fleet="fleet"
        :ships="ships"
        :shots="shooting?.opponentShots"
        :sunk="shooting?.sunkByOpponent"
        label="Your grid"
        readonly
        class="mt-2"
      />
      <ShipsLeft v-if="shooting" :fleet="fleet" :sunk="shooting.sunkByOpponent" class="mt-3" />
    </section>
  </div>
</template>
