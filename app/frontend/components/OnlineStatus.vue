<script setup lang="ts">
// Looks the same as app/views/users/_online_status.html.erb.
defineProps<{ online: boolean }>()
</script>

<template>
  <span
    class="status status-lg"
    :class="online ? 'bg-green-600' : 'bg-base-content/30'"
    role="img"
    :aria-label="online ? 'Online' : 'Offline'"
    :title="online ? 'Online' : 'Offline'"
  ></span>
</template>
