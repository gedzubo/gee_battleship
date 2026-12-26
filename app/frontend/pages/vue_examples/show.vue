<script setup lang="ts">
import { Head } from '@inertiajs/vue3'
import { ref } from 'vue'
import GameGrid from '~/components/GameGrid.vue'

// Rails sends these props from VueExamplesController.
defineProps<{ rows: string[]; columns: number[] }>()

const selectedCell = ref<string | null>(null)
</script>

<template>
  <Head title="The grid" />

  <h1 class="text-3xl font-bold">The grid</h1>
  <p class="mt-4" aria-live="polite">
    {{ selectedCell ? `You selected ${selectedCell}.` : 'Select a cell.' }}
  </p>

  <GameGrid v-model="selectedCell" :rows="rows" :columns="columns" class="mt-6" />
</template>
