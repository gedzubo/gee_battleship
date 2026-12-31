<script setup lang="ts">
// The panel beside the grid while a player places their fleet.
import ShipDrawing from '~/components/ShipDrawing.vue'
import type { ShipType } from '~/lib/fleet'

defineProps<{
  fleet: ShipType[]
  // Types of ship.
  placed: string[]
  held: string | null
  hint: string
}>()

const emit = defineEmits<{ pick: [type: string]; rotate: []; remove: [] }>()
</script>

<template>
  <section class="w-60" aria-labelledby="ship-tray-title">
    <h2 id="ship-tray-title" class="text-xl font-bold">Your ships</h2>
    <p class="mt-2 min-h-12" role="status">{{ hint }}</p>

    <ul class="mt-2 flex flex-col gap-1">
      <li v-for="ship in fleet" :key="ship.type">
        <button
          type="button"
          class="w-full cursor-pointer rounded-field border px-2 py-1 text-left"
          :class="
            held === ship.type ? 'border-base-content' : 'border-transparent hover:bg-base-200'
          "
          :aria-pressed="held === ship.type"
          :data-test="`pick-${ship.type}`"
          @click="emit('pick', ship.type)"
        >
          <span class="flex items-center justify-between text-sm">
            {{ ship.name }}
            <span v-if="placed.includes(ship.type)" class="flex items-center gap-1">
              <span class="icon-[lucide--check] size-4" aria-hidden="true"></span>
              Placed
            </span>
          </span>
          <ShipDrawing
            :ship="ship"
            class="h-8"
            :class="{ 'opacity-30': placed.includes(ship.type) }"
          />
        </button>
      </li>
    </ul>

    <div class="mt-4 flex gap-2">
      <button
        type="button"
        class="btn btn-outline"
        aria-keyshortcuts="R"
        :disabled="!held"
        data-test="rotate"
        @click="emit('rotate')"
      >
        <span class="icon-[lucide--rotate-cw] size-4" aria-hidden="true"></span>
        Rotate (R)
      </button>
      <button
        type="button"
        class="btn btn-outline"
        :disabled="!held || !placed.includes(held)"
        data-test="remove"
        @click="emit('remove')"
      >
        Remove
      </button>
    </div>
  </section>
</template>
