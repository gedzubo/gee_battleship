<script setup lang="ts">
import { Head, router } from '@inertiajs/vue3'
import { useTemplateRef } from 'vue'
import GameGrid from '~/components/GameGrid.vue'
import OnlineStatus from '~/components/OnlineStatus.vue'

// Rails sends these props from MatchesController. It keeps `opponent` and `result` up to date.
const props = defineProps<{
  id: number
  opponent: { username: string; online: boolean }
  result: 'won' | 'lost' | null
  rows: string[]
  columns: number[]
}>()

const dialog = useTemplateRef('dialog')

function resign() {
  router.post(`/matches/${props.id}/resignation`)
}
</script>

<template>
  <Head :title="`Match against ${opponent.username}`" />

  <div class="flex items-center justify-between gap-4">
    <h1 class="text-3xl font-bold">Match against {{ opponent.username }}</h1>
    <button
      v-if="!result"
      type="button"
      class="btn btn-outline"
      data-test="resign"
      @click="dialog?.showModal()"
    >
      Resign
    </button>
  </div>

  <section
    class="mt-6 flex max-w-sm items-center gap-3 rounded-box border border-base-300 p-4"
    aria-label="Opponent"
  >
    <OnlineStatus :online="opponent.online" />
    <span class="font-bold">{{ opponent.username }}</span>
  </section>

  <div role="status">
    <div v-if="result" class="mt-6 alert">
      <span v-if="result === 'won'">{{ opponent.username }} resigned. You won.</span>
      <span v-else>You resigned. {{ opponent.username }} won.</span>
      <a href="/" class="btn ml-auto btn-primary">Back to lobby</a>
    </div>
  </div>

  <p v-if="!result" class="mt-4">Placing ships isn't possible yet.</p>
  <GameGrid :rows="rows" :columns="columns" class="mt-6" />

  <dialog v-if="!result" ref="dialog" class="modal" aria-labelledby="resign-title">
    <div class="modal-box">
      <h2 id="resign-title" class="text-xl font-bold">Resign from this match?</h2>
      <p class="mt-4">{{ opponent.username }} will win.</p>
      <form method="dialog" class="modal-action">
        <button class="btn btn-outline">Keep playing</button>
        <button class="btn btn-primary" data-test="confirm-resign" @click="resign">Resign</button>
      </form>
    </div>
  </dialog>
</template>
