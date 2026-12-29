import type { Subscription } from '@rails/actioncable'
import { consumer } from './cable'
import { showLogoutNotice } from './logout_notice'

let sessionId: string | undefined
let subscription: Subscription | undefined

// Keeps the user online while a page is open. Rails names the session on pages for logged-in users.
export function updateHeartbeat() {
  keepAliveFor(document.querySelector<HTMLMetaElement>('meta[name="session-id"]')?.content)
}

// Browsers can keep a page for the Back button after leaving it, with its WebSocket still open.
window.addEventListener('pagehide', () => keepAliveFor(undefined))
window.addEventListener('pageshow', updateHeartbeat)

// The tab where the user logs out goes to the login page, so it doesn't need the notice.
document.addEventListener('submit', (event) => {
  if ((event.target as HTMLElement).matches('[data-log-out]')) keepAliveFor(undefined)
})

function keepAliveFor(newSessionId: string | undefined) {
  if (newSessionId === sessionId) return

  subscription?.unsubscribe()
  subscription = newSessionId ? subscribe() : undefined
  sessionId = newSessionId
}

function subscribe() {
  const heartbeat: Subscription = consumer.subscriptions.create('HeartbeatChannel', {
    // Answers the server instead of using a timer, because browsers slow down timers in background tabs.
    received: () => heartbeat.perform('reply'),
    // Rails tells the browser not to reconnect once the session has ended. A lost network does reconnect.
    disconnected: ({ willAttemptReconnect }: { willAttemptReconnect: boolean }) => {
      if (!willAttemptReconnect) showLogoutNotice()
    },
  })
  return heartbeat
}
