# Show the lobby with online users

Status: ready-for-agent
Blocked by: 01

## Why

Gives logged-in users a home, and the place where invitations and matches will appear.

## Notes

- Each user's lobby is different, so tell browsers that something changed and let each fetch its own copy. Turbo's page refreshes with morphing do this.

## Done when

- [ ] Logged-in users see the lobby at `/`, also straight after signing up or logging in, and visitors see the welcome page
- [ ] The lobby lists other online users alphabetically, without the current user
- [ ] The list updates by itself when someone comes online or leaves
- [ ] An empty list says that nobody else is online
- [ ] "How to play" can be opened from the lobby too
- [ ] The page follows `docs/design.md`
- [ ] `bin/ci` passes
