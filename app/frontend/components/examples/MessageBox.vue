<script setup lang="ts">
import { ref } from 'vue'

// Shows messages and a form. It doesn't know how messages are sent.
defineProps<{ title: string; messages: string[] }>()
const emit = defineEmits<{ send: [text: string] }>()

const text = ref('')

function submit() {
  if (!text.value.trim()) return

  emit('send', text.value)
  text.value = ''
}
</script>

<template>
  <section class="card card-border" :aria-label="title">
    <div class="card-body gap-4">
      <h2 class="text-xl font-bold">{{ title }}</h2>
      <slot></slot>

      <form class="flex gap-2" @submit.prevent="submit">
        <input v-model="text" class="input" aria-label="Message" maxlength="200" />
        <button class="btn btn-outline">Send</button>
      </form>

      <ul class="space-y-1">
        <li v-for="(message, index) in messages" :key="index">{{ message }}</li>
      </ul>
    </div>
  </section>
</template>
