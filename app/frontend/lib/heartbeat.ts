import type { Consumer, Subscription } from '@rails/actioncable'
import { showLogoutNotice } from './logout_notice'

let consumer: Consumer | undefined
let sessionId: string | undefined
let subscription: Subscription | undefined

// Uses the page's own WebSocket, which comes from Turbo on Hotwire pages and from lib/cable.ts on Vue pages.
export function startHeartbeat(pageConsumer: Consumer) {
  consumer = pageConsumer
  updateHeartbeat()
}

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
  if (!consumer || newSessionId === sessionId) return

  subscription?.unsubscribe()
  subscription = newSessionId ? subscribe(consumer, newSessionId) : undefined
  sessionId = newSessionId
}

function subscribe(consumer: Consumer, sessionId: string) {
  const channel = { channel: 'HeartbeatChannel', session_id: sessionId }
  const heartbeat: Subscription = consumer.subscriptions.create(channel, {
    // Answers the server instead of using a timer, because browsers slow down timers in background tabs.
    received: () => heartbeat.perform('reply'),
    // Rails tells the browser not to reconnect once the session has ended. A lost network does reconnect.
    disconnected: ({ willAttemptReconnect }: { willAttemptReconnect: boolean }) => {
      if (!willAttemptReconnect) showLogoutNotice()
    },
    // The page is from before a logout, and someone has logged in again since.
    rejected: showLogoutNotice,
  })
  return heartbeat
}
