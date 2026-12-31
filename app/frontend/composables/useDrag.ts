import { onUnmounted, ref } from 'vue'

export type Point = { x: number; y: number }

// A press that moves less than this many pixels is still a click.
const THRESHOLD = 5

type Handlers = {
  move: (point: Point) => void
  // Always comes right after a move to the same place.
  drop: () => void
  // The drag was interrupted, for example by the system or by a release that the page never saw.
  cancel: () => void
}

// Follows one pointer from press to release. `pointer` is where it is, or null when nothing is
// being dragged. While it is set, the page should cover itself with an element, so that the
// release doesn't also click whatever is under the pointer.
export function useDrag({ move, drop, cancel }: Handlers) {
  const pointer = ref<Point | null>(null)
  let press: { id: number; from: Point; onStart: () => void } | null = null

  // Call this from a pointerdown event.
  function start(event: PointerEvent, onStart: () => void) {
    if (press || !event.isPrimary || event.button !== 0) return

    press = { id: event.pointerId, from: pointOf(event), onStart }
    // The pointer soon leaves the element it pressed, so listen on the whole window.
    window.addEventListener('pointermove', onMove)
    window.addEventListener('pointerup', onUp)
    window.addEventListener('pointercancel', onCancel)
    window.addEventListener('scroll', onScroll)
  }

  function onMove(event: PointerEvent) {
    if (event.pointerId !== press?.id) return
    if (event.buttons === 0) return onCancel(event)

    const point = pointOf(event)
    if (!pointer.value) {
      const { from, onStart } = press
      if (Math.hypot(point.x - from.x, point.y - from.y) < THRESHOLD) return
      onStart()
    }
    pointer.value = point
    move(point)
  }

  function onUp(event: PointerEvent) {
    if (event.pointerId !== press?.id) return

    const dragged = pointer.value
    if (dragged) move(pointOf(event))
    stop()
    if (dragged) drop()
  }

  // The page moves under a pointer that stays still.
  function onScroll() {
    if (pointer.value) move(pointer.value)
  }

  function onCancel(event: PointerEvent) {
    if (event.pointerId !== press?.id) return

    const dragged = pointer.value
    stop()
    if (dragged) cancel()
  }

  function stop() {
    press = null
    pointer.value = null
    window.removeEventListener('pointermove', onMove)
    window.removeEventListener('pointerup', onUp)
    window.removeEventListener('pointercancel', onCancel)
    window.removeEventListener('scroll', onScroll)
  }

  onUnmounted(stop)

  return { pointer, start }
}

function pointOf(event: PointerEvent): Point {
  return { x: event.clientX, y: event.clientY }
}
