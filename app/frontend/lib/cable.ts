import { createConsumer } from '@rails/actioncable'

// A Vue page's one WebSocket connection to Rails. Hotwire pages use Turbo's. It opens when something first subscribes.
export const consumer = createConsumer()
