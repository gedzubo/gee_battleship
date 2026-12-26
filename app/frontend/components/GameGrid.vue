<script setup lang="ts">
// A player's 10×10 grid. Clicking a cell selects it.
defineProps<{ rows: string[]; columns: number[] }>()

// The selected cell, such as "B7". The parent shares it through v-model.
const selected = defineModel<string | null>({ default: null })
</script>

<template>
  <div
    class="inline-grid"
    :style="{ gridTemplateColumns: `repeat(${columns.length + 1}, 2.5rem)` }"
    role="group"
    aria-label="Grid"
  >
    <span></span>
    <span v-for="column in columns" :key="column" class="grid h-10 place-items-center text-sm">
      {{ column }}
    </span>

    <template v-for="row in rows" :key="row">
      <span class="grid size-10 place-items-center text-sm">{{ row }}</span>
      <button
        v-for="column in columns"
        :key="column"
        type="button"
        class="-mt-px -ml-px size-[calc(2.5rem+1px)] cursor-pointer border border-base-content/30 hover:bg-base-200"
        :class="{ 'ring-3 ring-base-content ring-inset': selected === `${row}${column}` }"
        :aria-label="`${row}${column}`"
        :aria-pressed="selected === `${row}${column}`"
        @click="selected = `${row}${column}`"
      ></button>
    </template>
  </div>
</template>
