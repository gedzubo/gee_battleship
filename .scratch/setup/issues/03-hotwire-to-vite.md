# Move Turbo and Stimulus to Vite

Status: resolved
Blocked by: 02

## Why

Leaves one JavaScript system to maintain.

## Done when

- [x] Turbo and Stimulus load from npm through Vite
- [x] `importmap-rails` and `stimulus-rails` (only needed for generators), the import map config, binstub and CI steps are gone
- [x] `stale_when_importmap_changes` is removed from `ApplicationController`
