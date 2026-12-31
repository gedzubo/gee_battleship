# Place ships by clicking

Status: resolved

## Why

Gives a page to try out early, and sets up the state and rules that dragging and random placement reuse.

## Notes

- Keep only the ships' positions as state in a `usePlacement()` composable. Compute the covered cells, whether a position fits, and whether the fleet is complete.
- Define the grid size and fleet in Ruby, and send them as props.
- Put the example fleets in a JSON file that the Ruby tests can read too.
- Finish the draft ship drawings from `docs/design.md`.
- Nothing is saved yet, so leave "Ready" out.

## Done when

- [x] The match page shows an empty grid with the five ships in a tray beside it
- [x] Clicking a ship and then a cell places it, and a placed ship can be moved, rotated and removed
- [x] R and the "Rotate" button both rotate the selected ship, and Escape cancels
- [x] The cells under the ship show whether it fits, without relying on colour
- [x] All of it works with only the keyboard
- [x] The TypeScript rules pass the shared example fleets: overlapping, off the grid, touching, incomplete and duplicated
- [x] `bin/ci` passes
