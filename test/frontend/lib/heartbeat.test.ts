import { afterEach, beforeEach, expect, test, vi } from 'vitest'
import { consumer } from '~/lib/cable'
import { startHeartbeat } from '~/lib/heartbeat'
import { showLogoutNotice } from '~/lib/logout_notice'

vi.mock('~/lib/logout_notice', () => ({ showLogoutNotice: vi.fn() }))

const subscription = { perform: vi.fn(), unsubscribe: vi.fn() }
const create = vi.spyOn(consumer.subscriptions, 'create')

function showPage(sessionId?: string) {
  document.head.innerHTML = sessionId ? `<meta name="session-id" content="${sessionId}">` : ''
  startHeartbeat(consumer)
}

beforeEach(() => {
  vi.clearAllMocks()
  create.mockReturnValue(subscription as never)
})
afterEach(() => showPage())

test('visitors open no connection', () => {
  showPage()
  expect(create).not.toHaveBeenCalled()
})

test('answers when the server asks', () => {
  showPage('1')
  const [, callbacks] = create.mock.calls[0]
  expect(subscription.perform).not.toHaveBeenCalled()

  callbacks!.received!({})
  expect(subscription.perform).toHaveBeenCalledExactlyOnceWith('reply')
})

test('keeps the same heartbeat from page to page', () => {
  showPage('1')
  showPage('1')
  expect(create).toHaveBeenCalledOnce()
  expect(subscription.unsubscribe).not.toHaveBeenCalled()
})

test('stops after logging out, and starts again for a new login', () => {
  showPage('1')
  showPage()
  expect(subscription.unsubscribe).toHaveBeenCalledOnce()

  showPage('2')
  expect(create).toHaveBeenCalledTimes(2)
})

test('stops when the browser leaves the page, and starts again if Back returns to it', () => {
  showPage('1')
  window.dispatchEvent(new Event('pagehide'))
  expect(subscription.unsubscribe).toHaveBeenCalledOnce()

  window.dispatchEvent(new Event('pageshow'))
  expect(create).toHaveBeenCalledTimes(2)
})

test('says so when the session has ended, but not when only the network has gone', () => {
  showPage('1')
  const [, callbacks] = create.mock.calls[0]

  callbacks!.disconnected!({ willAttemptReconnect: true })
  expect(showLogoutNotice).not.toHaveBeenCalled()

  callbacks!.disconnected!({ willAttemptReconnect: false })
  expect(showLogoutNotice).toHaveBeenCalledOnce()
})

test('says so on a page from before someone else logged in', () => {
  showPage('1')
  const [channel, callbacks] = create.mock.calls[0]
  expect(channel).toEqual({ channel: 'HeartbeatChannel', session_id: '1' })

  callbacks!.rejected!()
  expect(showLogoutNotice).toHaveBeenCalledOnce()
})

test('stops in the tab where the user logs out, which shows the login page instead', () => {
  showPage('1')
  document.body.innerHTML = '<form data-log-out></form>'
  document.querySelector('form')!.dispatchEvent(new Event('submit', { bubbles: true }))

  expect(subscription.unsubscribe).toHaveBeenCalledOnce()
})
