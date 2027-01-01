<script setup lang="ts">
// Both grids, once the fleets are locked: the opponent's, to shoot at, and the player's own.
import { computed, ref } from 'vue'
import GameGrid from '~/components/GameGrid.vue'
import ShipsLeft from '~/components/ShipsLeft.vue'
import { sameCell, type Cell, type PlacedShip, type ShipType, type Shot } from '~/lib/fleet'

const props = defineProps<{
  rows: string[]
  columns: number[]
  fleet: ShipType[]
  ships: PlacedShip[]
  yourShots: Shot[]
  opponentShots: Shot[]
  // The opponent's ships are only known once they are sunk.
  sunkByYou: PlacedShip[]
  sunkByOpponent: PlacedShip[]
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
  return props.yourShots.some((shot) => sameCell(shot, cell)) ? null : cell
})
</script>

<template>
  <div class="space-y-8">
    <section>
      <h2 class="text-xl font-bold">{{ opponent }}'s grid</h2>
      <GameGrid
        :rows="rows"
        :columns="columns"
        :fleet="fleet"
        :ships="sunkByYou"
        :sunk="sunkByYou"
        :shots="yourShots"
        :selected="selected"
        :readonly="!canShoot"
        :label="`${opponent}'s grid`"
        class="mt-2 transition-opacity"
        :class="{ 'opacity-50': !canShoot && !pending }"
        @point="pointedAt = $event"
        @choose="emit('shoot', $event)"
      />
      <ShipsLeft :fleet="fleet" :sunk="sunkByYou" class="mt-3" />
    </section>

    <section>
      <h2 class="text-xl font-bold">Your grid</h2>
      <GameGrid
        :rows="rows"
        :columns="columns"
        :fleet="fleet"
        :ships="ships"
        :shots="opponentShots"
        :sunk="sunkByOpponent"
        label="Your grid"
        readonly
        class="mt-2"
      />
      <ShipsLeft :fleet="fleet" :sunk="sunkByOpponent" class="mt-3" />
    </section>
  </div>
</template>
