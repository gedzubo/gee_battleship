<script setup lang="ts">
// Which ships of a fleet are still afloat. The numbers are their sizes in cells.
import { computed } from 'vue'
import type { PlacedShip, ShipType } from '~/lib/fleet'

const props = defineProps<{ fleet: ShipType[]; sunk: PlacedShip[] }>()

const ships = computed(() =>
  props.fleet.map((ship) => ({
    ...ship,
    isSunk: props.sunk.some(({ type }) => type === ship.type),
  })),
)
const left = computed(() => ships.value.filter(({ isSunk }) => !isSunk).length)
</script>

<template>
  <div class="text-sm">
    <p class="font-bold">Ships left: {{ left }} of {{ fleet.length }}</p>
    <ul class="mt-1 flex flex-wrap gap-x-4 gap-y-1">
      <li v-for="ship in ships" :key="ship.type" :data-test="`left-${ship.type}`">
        <template v-if="ship.isSunk">
          <s class="text-base-content/60">{{ ship.name }} ({{ ship.size }})</s>
          <span class="sr-only">, sunk</span>
        </template>
        <template v-else>{{ ship.name }} ({{ ship.size }})</template>
      </li>
    </ul>
  </div>
</template>
