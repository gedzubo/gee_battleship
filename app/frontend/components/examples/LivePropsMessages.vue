<script setup lang="ts">
import { router } from '@inertiajs/vue3'
import MessageBox from './MessageBox.vue'

// Rails owns the messages. When they change, Inertia fetches this prop again.
defineProps<{ messages: string[] }>()

function send(text: string) {
  router.post('/real-time-example', { text }, { preserveScroll: true, preserveState: true })
}
</script>

<template>
  <MessageBox title="Live props" :messages="messages" @send="send">
    <p>Rails saves the message, then tells every page to fetch the list again.</p>
  </MessageBox>
</template>
