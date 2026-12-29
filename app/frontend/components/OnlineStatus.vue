<script setup lang="ts">
// Looks the same as app/views/users/_online_status.html.erb.
defineProps<{ online: boolean }>()
</script>

<template>
  <span
    class="status status-lg"
    :class="
      online ? 'bg-green-600' : 'border-2 border-base-content/40 bg-transparent bg-none shadow-none'
    "
    role="img"
    :aria-label="online ? 'Online' : 'Offline'"
  ></span>
</template>
