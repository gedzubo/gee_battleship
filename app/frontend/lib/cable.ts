import { createConsumer } from '@rails/actioncable'

// The page's one WebSocket connection to Rails. It opens when something first subscribes.
export const consumer = createConsumer()
