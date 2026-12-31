# Test the whole journey and update the docs

Status: resolved
Blocked by: 02, 03, 04

## Why

Shows that the parts work together, and keeps the public docs accurate.

## Done when

- [x] A browser test with two sessions covers it all: one player drags and clicks ships into place, the other places them at random, and both get ready and see it live
- [x] The defaults in the spec have been tried, and the spec records what changed
- [x] The README status and feature list say that placement works
- [x] The V1 roadmap marks step 4 as done and links to this spec
- [x] `docs/technical-notes.md` explains the placement state, dragging, and why the rules exist twice
- [x] `bin/ci` passes
