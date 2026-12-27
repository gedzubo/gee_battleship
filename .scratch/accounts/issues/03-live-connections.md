# Tie live connections to sessions

Status: resolved
Blocked by: 01

## Why

A WebSocket that is already open survives logout. The lobby would then show the user as online.

## Notes

- The generated connection is identified by user, so closing it would also disconnect the user's other devices. Identify it by session instead, and get the user from the session.
- End the session before closing its connections, and tell the browser not to reconnect.

## Done when

- [x] A connection without a valid session is rejected
- [x] Channels can read the current user
- [x] Logging out closes the connections in every tab of that browser
- [x] The same user stays connected in another browser
- [x] Live props and the handwritten channel both still work when logged in
- [x] `bin/ci` passes
