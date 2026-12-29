# Test the whole journey and update the docs

Status: ready-for-agent
Blocked by: 03, 05

## Why

Shows that the parts work together, and keeps the public docs accurate.

## Done when

- [ ] A browser test with two sessions covers it all: both users see each other online, one invites, the other accepts, both reach the match, one resigns, and both see the result
- [ ] The README status and feature list say that the lobby works
- [ ] The V1 roadmap marks step 3 as done and links to this spec
- [ ] `docs/technical-notes.md` explains how the app knows who is online, and why the heartbeat goes both ways
- [ ] `bin/ci` passes
