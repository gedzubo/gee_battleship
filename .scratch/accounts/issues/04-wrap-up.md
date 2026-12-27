# Test the whole journey and update the docs

Status: ready-for-agent
Blocked by: 02, 03

## Why

Shows that the parts work together, and keeps the public docs accurate.

## Done when

- [ ] A browser test signs up two users in separate browser sessions. Each sees their own username on a Hotwire page and a Vue page, and one logging out leaves the other logged in.
- [ ] The README status and feature list say that accounts work
- [ ] The V1 roadmap marks step 2 as done and links to this spec
- [ ] `docs/technical-notes.md` explains why users have no email address, and why connections belong to sessions
- [ ] `bin/ci` passes
