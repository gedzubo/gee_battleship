// Entry file for the Hotwire pages. The main layout loads it on every page.
import { cable } from '@hotwired/turbo-rails'
import '~/controllers'
import { consumer } from '~/lib/cable'
import { updateHeartbeat } from '~/lib/heartbeat'
import '~/lib/refresh'
import '~/lib/visit'

// Turbo would otherwise open a second WebSocket.
cable.setConsumer(consumer)

// Turbo changes page without reloading this file, so check again on each page.
document.addEventListener('turbo:load', updateHeartbeat)
