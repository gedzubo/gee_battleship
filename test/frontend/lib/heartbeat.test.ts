import { afterEach, beforeEach, expect, test, vi } from 'vitest'
import { consumer } from '~/lib/cable'
import { updateHeartbeat } from '~/lib/heartbeat'

const subscription = { perform: vi.fn(), unsubscribe: vi.fn() }
const create = vi.spyOn(consumer.subscriptions, 'create')

function showPage(sessionId?: string) {
  document.head.innerHTML = sessionId ? `<meta name="session-id" content="${sessionId}">` : ''
  updateHeartbeat()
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
