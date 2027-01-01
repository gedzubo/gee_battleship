# Take turns shooting

Status: resolved

## Why

The core of the game, and the base for everything after it.

## Notes

- Pick the first player in the same transaction that locks the second fleet.
- Save a shot while the match is locked. Unique indexes on the shot's number and on the shooter's cell are a second safeguard.
- Send each player their own view: both lists of shots, but never the opponent's ships.
- Use `GameGrid` for both grids.

## Done when

- [x] Once both fleets are locked, both pages show two grids and whose turn it is
- [x] Clicking a cell, or pressing Enter on it, shoots, and both players see a hit or miss live
- [x] The opponent's grid is faded and can't be shot at while waiting
- [x] The server refuses a shot out of turn, at the same cell twice, off the grid, before both are ready, after the match, and from anyone but the two players
- [x] A test proves that the opponent's ships are never in the page data
- [x] `bin/ci` passes
