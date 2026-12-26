<script setup lang="ts">
import { onUnmounted, ref } from 'vue'
import { consumer } from '~/lib/cable'
import MessageBox from './MessageBox.vue'

// This page owns the messages, and adds each one as it arrives.
const messages = ref<string[]>([])
const connected = ref(false)

const channel = consumer.subscriptions.create('ExampleChannel', {
  connected: () => (connected.value = true),
  disconnected: () => (connected.value = false),
  received: (data: { text: string }) => messages.value.push(data.text),
})

onUnmounted(() => channel.unsubscribe())

function send(text: string) {
  channel.perform('speak', { text })
}
</script>

<template>
  <MessageBox title="Own channel" :messages="messages" @send="send">
    <p>The message itself goes to every page. Nothing is saved.</p>
    <p role="status">{{ connected ? 'Connected' : 'Connecting…' }}</p>
  </MessageBox>
</template>
