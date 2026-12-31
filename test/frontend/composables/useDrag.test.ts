import { mount } from '@vue/test-utils'
import { expect, test, vi } from 'vitest'
import { useDrag } from '~/composables/useDrag'

function setUp() {
  const handlers = { start: vi.fn(), move: vi.fn(), drop: vi.fn(), cancel: vi.fn() }
  let drag!: ReturnType<typeof useDrag>
  const page = mount({
    setup() {
      drag = useDrag(handlers)
      return () => null
    },
  })
  const event = (type: string, x: number, options = {}) =>
    new PointerEvent(type, { clientX: x, isPrimary: true, pointerId: 1, buttons: 1, ...options })

  return {
    ...handlers,
    page,
    pointer: drag.pointer,
    press: (options = {}) => drag.start(event('pointerdown', 0, options), handlers.start),
    send: (type: string, x: number, options = {}) => window.dispatchEvent(event(type, x, options)),
  }
}

test('follows the pointer until it is released', () => {
  const { press, send, start, move, drop, pointer } = setUp()

  press()
  send('pointermove', 20)
  send('pointermove', 30)
  expect(pointer.value).toEqual({ x: 30, y: 0 })
  send('pointerup', 40)
  send('pointermove', 50)

  expect(start).toHaveBeenCalledOnce()
  expect(move).toHaveBeenCalledTimes(3)
  expect(move).toHaveBeenLastCalledWith({ x: 40, y: 0 })
  expect(drop).toHaveBeenCalledOnce()
  expect(pointer.value).toBeNull()
})

test('leaves a press that hardly moves as a click', () => {
  const { press, send, start, drop } = setUp()

  press()
  send('pointermove', 2)
  send('pointerup', 2)

  expect(start).not.toHaveBeenCalled()
  expect(drop).not.toHaveBeenCalled()
})

test.each([
  ['the browser interrupts it', 'pointercancel', {}],
  ['the release was missed', 'pointermove', { buttons: 0 }],
])('cancels when %s', (_, type, options) => {
  const { press, send, drop, cancel, pointer } = setUp()

  press()
  send('pointermove', 20)
  send(type, 30, options)

  expect(cancel).toHaveBeenCalledOnce()
  expect(drop).not.toHaveBeenCalled()
  expect(pointer.value).toBeNull()
})

test('ignores other buttons and other pointers', () => {
  const { press, send, start } = setUp()

  press({ button: 2 })
  send('pointermove', 20)
  press()
  send('pointermove', 20, { pointerId: 2 })

  expect(start).not.toHaveBeenCalled()
})

test('stops listening when its component goes away', () => {
  const { page, press, send, start } = setUp()

  press()
  page.unmount()
  send('pointermove', 20)

  expect(start).not.toHaveBeenCalled()
})
