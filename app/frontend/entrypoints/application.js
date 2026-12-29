// Entry file for the Hotwire pages. The main layout loads it on every page.
import { cable } from '@hotwired/turbo-rails'
import '~/controllers'
import { startHeartbeat, updateHeartbeat } from '~/lib/heartbeat'
import '~/lib/refresh'
import '~/lib/visit'

// Share Turbo's WebSocket. Lists that update by themselves have already asked for it by now.
cable.getConsumer().then(startHeartbeat)

// Turbo changes page without reloading this file, so check again on each page.
document.addEventListener('turbo:load', updateHeartbeat)
