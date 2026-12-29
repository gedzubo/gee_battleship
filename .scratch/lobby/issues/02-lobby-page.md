# Show the lobby with online users

Status: resolved
Blocked by: 01

## Why

Gives logged-in users a home, and the place where invitations and matches will appear.

## Notes

- Each user's lobby is different, so tell browsers that something changed and let each fetch its own copy. Turbo's page refreshes with morphing do this.

## Done when

- [x] Logged-in users see the lobby at `/`, also straight after signing up or logging in, and visitors see the welcome page
- [x] The lobby lists other online users alphabetically, without the current user
- [x] The list updates by itself when someone comes online or leaves
- [x] An empty list says that nobody else is online
- [x] "How to play" can be opened from the lobby too
- [x] The page follows `docs/design.md`
- [x] `bin/ci` passes
