// Entry file for the Vue pages. Only the Inertia layout loads it.
import { actionCable } from '@inertiajs/core/actionCable'
import { createInertiaApp } from '@inertiajs/vue3'
import { consumer } from '~/lib/cable'
import { updateHeartbeat } from '~/lib/heartbeat'

updateHeartbeat()

createInertiaApp({
  pages: '../pages',
  title: (title) => (title ? `${title} - Gee Battleship` : 'Gee Battleship'),
  // Lets live props hear from Rails when their data changes.
  live: actionCable({ consumer }),
})
