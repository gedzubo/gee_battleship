<script setup lang="ts">
// The panel beside the grid while a player places their fleet.
import { useTemplateRef } from 'vue'
import ShipDrawing from '~/components/ShipDrawing.vue'
import type { ShipType } from '~/lib/fleet'

defineProps<{
  fleet: ShipType[]
  // Types of ship.
  placed: string[]
  held: string | null
  hint: string
  // Whether the hint is about a problem.
  warning: boolean
  canGetReady: boolean
}>()

const emit = defineEmits<{
  pick: [type: string]
  // `grabbed` counts cells from the start of the ship to the pointer.
  press: [type: string, grabbed: number, event: PointerEvent]
  rotate: []
  remove: []
  random: []
  ready: []
}>()

const tray = useTemplateRef('tray')

function press(ship: ShipType, event: PointerEvent) {
  const drawing = (event.currentTarget as HTMLElement).querySelector('svg')!.getBoundingClientRect()
  const cell = Math.floor(((event.clientX - drawing.left) / drawing.width) * ship.size)
  emit('press', ship.type, Math.min(Math.max(cell, 0), ship.size - 1), event)
}

// Whether a position in the window is over the tray.
function contains({ x, y }: { x: number; y: number }) {
  const area = tray.value!.getBoundingClientRect()
  return x >= area.left && x <= area.right && y >= area.top && y <= area.bottom
}

defineExpose({ contains })
</script>

<template>
  <section ref="tray" class="w-60" aria-labelledby="ship-tray-title">
    <h2 id="ship-tray-title" class="text-xl font-bold">Your ships</h2>
    <p class="mt-2 min-h-12" :class="{ 'text-red-700': warning }" role="status">{{ hint }}</p>

    <ul class="mt-2 flex flex-col gap-1">
      <li v-for="ship in fleet" :key="ship.type">
        <button
          type="button"
          class="w-full cursor-pointer touch-none rounded-field border px-2 py-1 text-left outline-base-content focus-visible:outline-2"
          :class="
            held === ship.type ? 'border-base-content' : 'border-transparent hover:bg-base-200'
          "
          :aria-pressed="held === ship.type"
          :data-test="`pick-${ship.type}`"
          @pointerdown="press(ship, $event)"
          @click="emit('pick', ship.type)"
        >
          <span class="flex items-center justify-between text-sm">
            {{ ship.name }}
            <span v-if="placed.includes(ship.type)" class="flex items-center gap-1 text-green-700">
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
    <button type="button" class="btn mt-2 btn-outline" data-test="random" @click="emit('random')">
      <span class="icon-[lucide--shuffle] size-4" aria-hidden="true"></span>
      Place at random
    </button>

    <button
      type="button"
      class="btn mt-6 w-full btn-primary"
      :disabled="!canGetReady"
      aria-describedby="ready-note"
      data-test="ready"
      @click="emit('ready')"
    >
      Ready
    </button>
    <p id="ready-note" class="mt-2 text-sm">You can't move your ships after this.</p>
  </section>
</template>
