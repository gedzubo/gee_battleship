<script setup lang="ts">
import { Head } from '@inertiajs/vue3'
import ChannelMessages from '~/components/examples/ChannelMessages.vue'
import LivePropsMessages from '~/components/examples/LivePropsMessages.vue'

defineProps<{ messages: string[] }>()
</script>

<template>
  <Head title="Real time" />

  <h1 class="text-3xl font-bold">Real time</h1>
  <p class="mt-4">Open this page in two windows. What you send in one appears in both.</p>

  <div class="mt-6 grid items-start gap-6 md:grid-cols-2">
    <LivePropsMessages :messages="messages" />
    <ChannelMessages />
  </div>
</template>
