# Tell other tabs about a logout

Status: ready-for-agent
Blocked by: 01

## Why

A tab left open after logging out looks usable, but nothing in it works any more.

## Notes

- Logging out already closes the session's connections and tells the browser not to reconnect. Action Cable reports this to subscriptions as `willAttemptReconnect: false`, unlike a lost network.

## Done when

- [ ] Logging out in one tab covers that browser's other tabs with "You have logged out" and a "Log in" button
- [ ] It works on Hotwire and Vue pages, and the page underneath can't be used
- [ ] The user's other browsers don't show it, and neither does a tab that has only lost its network
- [ ] `bin/ci` passes
