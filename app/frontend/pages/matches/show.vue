<script setup lang="ts">
import { Head, router } from '@inertiajs/vue3'
import { computed, ref, useTemplateRef } from 'vue'
import FleetPlacement from '~/components/FleetPlacement.vue'
import GameGrid from '~/components/GameGrid.vue'
import OnlineStatus from '~/components/OnlineStatus.vue'
import type { PlacedShip, ShipType } from '~/lib/fleet'

// Rails sends these props from MatchesController. It keeps `opponent`, `result`
// and `placement` up to date.
const props = defineProps<{
  id: number
  opponent: { username: string; online: boolean }
  result: 'won' | 'lost' | null
  // `ships` is empty until the player is ready. The opponent's ships are never sent.
  placement: { ready: boolean; opponentReady: boolean; ships: PlacedShip[] }
  rows: string[]
  columns: number[]
  fleet: ShipType[]
}>()

const dialog = useTemplateRef('dialog')

const sending = ref(false)
const error = ref<string | null>(null)

const progress = computed(() => {
  const { ready, opponentReady } = props.placement
  const { username } = props.opponent
  if (ready && opponentReady) return "Both fleets are ready. Shooting isn't possible yet."
  if (ready) return `Your fleet is locked. Waiting for ${username} to get ready.`
  if (opponentReady) return `${username} is ready and waiting for you.`
  return 'Place your ships, then press Ready.'
})

function getReady(ships: PlacedShip[]) {
  router.post(
    `/matches/${props.id}/fleet`,
    { ships },
    {
      preserveScroll: true,
      onStart: () => {
        sending.value = true
        error.value = null
      },
      // Kept here, because the next live update would clear the errors that Rails sent.
      onError: (errors) => (error.value = errors.fleet ?? null),
      onFinish: () => (sending.value = false),
    },
  )
}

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
    <span
      v-if="!result && placement.opponentReady"
      class="ml-auto flex items-center gap-1 text-sm text-green-700"
    >
      <span class="icon-[lucide--check] size-4" aria-hidden="true"></span>
      Ready
    </span>
  </section>

  <div role="status">
    <div v-if="result" class="mt-6 alert">
      <span v-if="result === 'won'">{{ opponent.username }} resigned. You won.</span>
      <span v-else>You resigned. {{ opponent.username }} won.</span>
      <a href="/" class="btn ml-auto btn-primary">Back to lobby</a>
    </div>
    <p v-else class="mt-4">{{ progress }}</p>
  </div>

  <div v-if="error && !placement.ready && !result" class="mt-4 alert alert-error" role="alert">
    {{ error }}
  </div>

  <FleetPlacement
    v-if="!result && !placement.ready"
    :rows="rows"
    :columns="columns"
    :fleet="fleet"
    :sending="sending"
    class="mt-6"
    @ready="getReady"
  />
  <GameGrid
    v-else
    :rows="rows"
    :columns="columns"
    :fleet="fleet"
    :ships="placement.ships"
    readonly
    class="mt-6"
  />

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
