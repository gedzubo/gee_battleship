# Tell other tabs about a logout

Status: resolved
Blocked by: 01

## Why

A tab left open after logging out looks usable, but nothing in it works any more.

## Notes

- Logging out already closes the session's connections and tells the browser not to reconnect. Action Cable reports this to subscriptions as `willAttemptReconnect: false`, unlike a lost network.

## Done when

- [x] Logging out in one tab covers that browser's other tabs with "You have logged out" and a "Log in" button
- [x] It works on Hotwire and Vue pages, and the page underneath can't be used
- [x] The user's other browsers don't show it, and neither does a tab that has only lost its network
- [x] `bin/ci` passes
