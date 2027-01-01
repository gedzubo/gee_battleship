<script setup lang="ts">
// The most important message on the match page. It is black when the player has something to do,
// and stays in view while the page scrolls. The slot is for a button.
import { computed } from 'vue'
import type { Status } from '~/lib/match_status'

const props = defineProps<{ status: Status }>()

const icons = {
  place: 'icon-[lucide--ship]',
  shoot: 'icon-[lucide--crosshair]',
  wait: 'icon-[lucide--hourglass]',
  won: 'icon-[lucide--trophy]',
  lost: 'icon-[lucide--flag]',
}

const isDark = computed(() => !['wait', 'lost'].includes(props.status.kind))
</script>

<template>
  <!-- Screen readers announce changes inside this element, so it has to stay on the page itself. -->
  <div role="status" class="sticky top-2 z-20">
    <!-- A new key makes a new element, which plays the animation again. -->
    <div
      :key="`${status.title} ${status.detail}`"
      class="flex min-h-20 items-center gap-4 rounded-box px-5 py-3 motion-safe:animate-arrive"
      :class="isDark ? 'bg-base-content text-base-100' : 'bg-base-200'"
      :data-test="`status-${status.kind}`"
    >
      <span class="size-8 shrink-0" :class="icons[status.kind]" aria-hidden="true"></span>
      <div class="flex-1">
        <p class="text-2xl font-bold">{{ status.title }}</p>
        <p>{{ status.detail }}</p>
      </div>
      <slot></slot>
    </div>
  </div>
</template>
