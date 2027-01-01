// Entry file for the Vue pages. Only the Inertia layout loads it.
import { actionCable } from '@inertiajs/core/actionCable'
import { createInertiaApp } from '@inertiajs/vue3'
import { consumer } from '~/lib/cable'
import { startHeartbeat } from '~/lib/heartbeat'

startHeartbeat(consumer)

createInertiaApp({
  pages: '../pages',
  title: (title) => (title ? `${title} - Gee Battleship` : 'Gee Battleship'),
  // Lets live props hear from Rails when their data changes. They also update in a tab that is out
  // of sight, because its title says when it is your turn.
  live: actionCable({ consumer, pauseWhenHidden: false }),
})
