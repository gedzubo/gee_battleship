<script setup lang="ts">
import { Head, router } from '@inertiajs/vue3'
import { computed, ref, useTemplateRef, watch } from 'vue'
import FleetPlacement from '~/components/FleetPlacement.vue'
import GameGrid from '~/components/GameGrid.vue'
import MatchGrids from '~/components/MatchGrids.vue'
import OnlineStatus from '~/components/OnlineStatus.vue'
import StatusBanner from '~/components/StatusBanner.vue'
import type { Cell, PlacedShip, Shooting, ShipType } from '~/lib/fleet'
import { matchStatus, type Placement, type Result } from '~/lib/match_status'

// Rails sends these props from MatchesController. It keeps `opponent`, `result`,
// `placement` and `shooting` up to date.
const props = defineProps<{
  id: number
  opponent: { username: string; online: boolean }
  result: Result | null
  // `ships` is empty until the player is ready, and `opponentShips` until the match is over.
  placement: Placement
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

// By then, another tab has shot and the opponent has answered, so the message is out of date.
watch(
  () => props.shooting?.yourTurn,
  (yourTurn) => {
    if (yourTurn) shotError.value = null
  },
)

const canShoot = computed(() => !props.result && !!props.shooting?.yourTurn && !pending.value)

const status = computed(() => matchStatus(props))

// The browser tab shows this too, for players who are looking at another one.
const title = computed(() => {
  const match = `Match against ${props.opponent.username}`
  return status.value.kind === 'shoot' ? `Your turn – ${match}` : match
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
  <Head :title="title" />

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

  <StatusBanner :status="status" class="mt-6">
    <a v-if="result" href="/" class="btn" :class="{ 'btn-primary': !result.won }">Back to lobby</a>
  </StatusBanner>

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
