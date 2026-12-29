# Know who is online

Status: ready-for-agent

## Why

The lobby lists online users, and the match page shows whether the opponent is there.

## Notes

- Keep one row per open connection, with its session and the time of its last reply. Work out "online" from recent rows, so that rows left by a crash don't count.
- A channel's `periodically` can ask every 10 seconds. The browser must answer from the message handler, not from a timer.
- Hotwire and Vue pages load different JavaScript, and both must reply. Share one WebSocket per page: turbo-rails creates its own consumer unless given one.
- Announce a change only when the user goes online or offline, not for each connection.

## Done when

- [ ] A logged-in user is online on every Hotwire and Vue page, and visitors open no connection
- [ ] Closing the last tab makes the user offline after 5 seconds, and refreshing never does
- [ ] Logging out makes the user offline immediately, unless they are connected through another session
- [ ] A connection that stops replying stops counting after 25 seconds
- [ ] Rows left by a server crash don't keep anyone online, and are eventually deleted
- [ ] Tried in a real browser: a tab hidden for over 5 minutes stays online, and a laptop waking from sleep comes back online
- [ ] `bin/ci` passes
