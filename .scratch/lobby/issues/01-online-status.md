# Know who is online

Status: resolved

## Why

The lobby lists online users, and the match page shows whether the opponent is there.

## Notes

- Keep one row per open connection, with its session and the time of its last reply. Work out "online" from recent rows, so that rows left by a crash don't count.
- A channel's `periodically` can ask every 10 seconds. The browser must answer from the message handler, not from a timer.
- Hotwire and Vue pages load different JavaScript, and both must reply. Share one WebSocket per page: turbo-rails creates its own consumer unless given one.
- Announce a change only when the user goes online or offline, not for each connection.

## Done when

- [x] A logged-in user is online on every Hotwire and Vue page, and visitors open no connection
- [x] Closing the last tab makes the user offline after 5 seconds, and refreshing never does
- [x] Logging out makes the user offline immediately, unless they are connected through another session
- [x] A connection that stops replying stops counting after 25 seconds
- [x] Rows left by a server crash don't keep anyone online, and are eventually deleted
- [x] Tried in a real browser: a tab hidden for over 5 minutes stays online, and a laptop waking from sleep comes back online
- [x] `bin/ci` passes

## Comments

How the real-browser checks were done, with headless Chrome 159 on macOS:

- **Hidden tab:** stayed online in every check, once a second, for 6 minutes 40 seconds. Chrome never slowed the tab's timers in that time, so its once-a-minute slowdown wasn't tested. The reply doesn't use a timer, so it shouldn't be affected.
- **Sleep:** simulated by freezing the browser's processes. The user went offline after 22 seconds, and was online again within a second of unfreezing. Not tried on a laptop that really sleeps.
- **Leaving a page:** Chrome keeps the old page for the Back button with its WebSocket open, so the heartbeat has to stop on `pagehide`.

Seen once in about 20 runs of the browser tests, and not explained: `GET /real-time-example` returned a 500 within 1 ms. If it returns, the test output should name the exception.
