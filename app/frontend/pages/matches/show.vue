<script setup lang="ts">
import { Head, router } from '@inertiajs/vue3'
import { computed, ref, useTemplateRef } from 'vue'
import FleetPlacement from '~/components/FleetPlacement.vue'
import GameGrid from '~/components/GameGrid.vue'
import MatchGrids from '~/components/MatchGrids.vue'
import OnlineStatus from '~/components/OnlineStatus.vue'
import type { Cell, PlacedShip, Shooting, ShipType } from '~/lib/fleet'

// Rails sends these props from MatchesController. It keeps `opponent`, `result`,
// `placement` and `shooting` up to date.
const props = defineProps<{
  id: number
  opponent: { username: string; online: boolean }
  result: { won: boolean; endedBy: 'resignation' | 'sunk_fleet' } | null
  // `ships` is empty until the player is ready, and `opponentShips` until the match is over.
  placement: {
    ready: boolean
    opponentReady: boolean
    ships: PlacedShip[]
    opponentShips: PlacedShip[]
  }
  // Null until both fleets are locked.
  shooting: Shooting | null
  rows: string[]
  columns: number[]
  fleet: ShipType[]
}>()

const dialog = useTemplateRef('dialog')

const sending = ref(false)
const error = ref<string | null>(null)

// The cell just shot at. Only Rails knows whether it hit, so nothing more shows until it answers.
const pending = ref<Cell | null>(null)
const shotError = ref<string | null>(null)

const canShoot = computed(() => !props.result && !!props.shooting?.yourTurn && !pending.value)

const outcome = computed(() => {
  if (!props.result) return null

  const { won, endedBy } = props.result
  const { username } = props.opponent
  if (endedBy === 'sunk_fleet') {
    return won ? `You sank ${username}'s fleet. You won.` : `${username} sank your fleet. You lost.`
  }
  return won ? `${username} resigned. You won.` : `You resigned. ${username} won.`
})

const progress = computed(() => {
  const { ready, opponentReady } = props.placement
  const { username } = props.opponent
  if (props.shooting) {
    return props.shooting.yourTurn
      ? `Your turn. Choose a cell on ${username}'s grid.`
      : `Waiting for ${username} to shoot.`
  }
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

function shoot({ row, column }: Cell) {
  if (!canShoot.value) return

  // Set here and not in onStart, so that a double click can't shoot twice.
  pending.value = { row, column }
  shotError.value = null
  router.post(
    `/matches/${props.id}/shots`,
    { shot: { row, column } },
    {
      preserveScroll: true,
      onError: (errors) => (shotError.value = errors.shot ?? null),
      onFinish: () => (pending.value = null),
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
      v-if="!result && !shooting && placement.opponentReady"
      class="ml-auto flex items-center gap-1 text-sm text-green-700"
    >
      <span class="icon-[lucide--check] size-4" aria-hidden="true"></span>
      Ready
    </span>
  </section>

  <div role="status">
    <div v-if="result" class="mt-6 alert">
      <span>{{ outcome }}</span>
      <a href="/" class="btn ml-auto btn-primary">Back to lobby</a>
    </div>
    <p v-else class="mt-4">{{ progress }}</p>
  </div>

  <div v-if="error && !placement.ready && !result" class="mt-4 alert alert-error" role="alert">
    {{ error }}
  </div>

  <div v-if="shotError && !result" class="mt-4 alert alert-error" role="alert">
    {{ shotError }}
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
  <MatchGrids
    v-else-if="shooting || result"
    :rows="rows"
    :columns="columns"
    :fleet="fleet"
    :ships="placement.ships"
    :opponent-ships="placement.opponentShips"
    :shooting="shooting"
    :opponent="opponent.username"
    :can-shoot="canShoot"
    :pending="pending"
    :is-over="!!result"
    class="mt-6"
    @shoot="shoot"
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
