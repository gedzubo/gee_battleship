<script setup lang="ts">
// A ship seen from above, 40 units to a cell. Horizontal ships point right, vertical ones down.
import { computed } from 'vue'
import type { Direction, ShipType } from '~/lib/fleet'

const { ship, direction = 'horizontal' } = defineProps<{ ship: ShipType; direction?: Direction }>()

const length = computed(() => ship.size * 40)
const horizontal = computed(() => direction === 'horizontal')
</script>

<template>
  <svg
    :viewBox="horizontal ? `0 0 ${length} 40` : `0 0 40 ${length}`"
    class="fill-base-content stroke-base-content"
    stroke-width="0"
    stroke-linejoin="round"
    aria-hidden="true"
  >
    <g :transform="horizontal ? undefined : 'translate(40 0) rotate(90)'">
      <template v-if="ship.type === 'carrier'">
        <path class="hull" d="M4 8H170L197 14V30L186 33H4Z" />
        <path class="line" d="M12 20H186" stroke-dasharray="8 6" />
        <path class="line" d="M60 32L150 10" />
        <rect x="92" y="25" width="34" height="7" />
      </template>

      <template v-else-if="ship.type === 'battleship'">
        <path class="hull" d="M4 12Q4 9 8 9H124Q146 10 157 20Q146 30 124 31H8Q4 31 4 28Z" />
        <circle cx="26" cy="20" r="6" />
        <path class="gun" d="M26 18h-15M26 22h-15" />
        <rect class="deck" x="46" y="13" width="42" height="14" rx="3" />
        <circle cx="58" cy="20" r="3.5" />
        <circle cx="74" cy="20" r="3.5" />
        <circle cx="103" cy="20" r="6" />
        <path class="gun" d="M103 18h15M103 22h15" />
        <circle cx="128" cy="20" r="6" />
        <path class="gun" d="M128 18h15M128 22h15" />
      </template>

      <template v-else-if="ship.type === 'cruiser'">
        <path class="hull" d="M4 12Q4 9 8 9H84Q106 10 117 20Q106 30 84 31H8Q4 31 4 28Z" />
        <circle cx="26" cy="20" r="6" />
        <path class="gun" d="M26 18h-15M26 22h-15" />
        <rect class="deck" x="42" y="14" width="28" height="12" rx="3" />
        <circle cx="56" cy="20" r="3" />
        <circle cx="86" cy="20" r="6" />
        <path class="gun" d="M86 18h15M86 22h15" />
      </template>

      <template v-else-if="ship.type === 'submarine'">
        <rect class="hull" x="10" y="12" width="106" height="16" rx="8" />
        <path d="M4 11L14 17V23L4 29Z" />
        <rect x="50" y="15" width="22" height="10" rx="5" />
        <path class="line" d="M86 8V32" style="stroke-width: 3" />
      </template>

      <template v-else-if="ship.type === 'destroyer'">
        <path class="hull" d="M4 12Q4 9 8 9H44Q66 10 77 20Q66 30 44 31H8Q4 31 4 28Z" />
        <rect class="deck" x="16" y="14" width="18" height="12" rx="3" />
        <circle cx="48" cy="20" r="6" />
        <path class="gun" d="M48 18h15M48 22h15" />
      </template>
    </g>
  </svg>
</template>

<style scoped>
.hull {
  fill: color-mix(in oklab, var(--color-base-content) 18%, var(--color-base-100));
  stroke-width: 1.5;
}

.deck {
  fill: var(--color-base-100);
  stroke-width: 1.5;
}

.line {
  stroke-width: 1.5;
}

.gun {
  stroke-width: 2;
}
</style>
