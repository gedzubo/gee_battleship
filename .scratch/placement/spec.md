# Placement

Step 4 of [V1](../../docs/roadmap/v1.md): both players place their fleets on the match page and lock them.

**Done when** two people in separate browsers can each place five ships, by dragging, by clicking or at random, press "Ready", and see live that both fleets are ready.

## What people see

```
Match against Bob                     [Resign]

    1 2 3 4 5 6 7 8 9 10    Your ships
  A . . . . . . . . . .     ■ ■ ■ ■ ■  Carrier
  B . ■ ■ ■ ■ . . . . .     ✓ placed   Battleship
  C . . . . . . . . . .     ■ ■ ■      Cruiser
  D . . . . . . . . . .     ■ ■ ■      Submarine
  ...                       ■ ■        Destroyer

                            [Rotate] [Place at random]
                            [Ready]
```

- **The grid starts empty**, with the five ships in a tray beside it.
- **To place a ship**, drag it onto the grid, or click it and then click a cell. A placed ship can be moved in the same ways.
- **To rotate a ship**, press R, even while dragging, or use the "Rotate" button.
- **While a ship is over the grid**, the cells under it show whether it fits: solid grey if it does, light red with a dashed outline and a cross if it doesn't. A ship dropped where it doesn't fit returns to where it came from.
- **"Place at random"** rearranges all five ships without asking.
- **"Ready"** is available once all five ships are placed. It locks the fleet for good, and the tray disappears.
- **A ready player** sees "Waiting for Bob to get ready". The opponent sees "Alice is ready and waiting for you", but nothing about Alice's progress before that.
- **When both are ready**, the page says "Both fleets are ready. Shooting isn't possible yet." until step 5.
- **Resigning** works throughout.

## Decisions

| Decision | Why |
|---|---|
| Put the tray beside the grid | Everything is visible at once, and the grid can stay put when the opponent's grid takes the tray's place in step 5. A toolbar above pushes the grid down, and placing one ship at a time makes it awkward to move an earlier one. |
| Make the tray a self-contained panel, without a hide button | It disappears by itself after "Ready". It can move into a sidebar or tab later. |
| Send the fleet to the server only on "Ready" | One request and one check, and no rules for half a fleet. A refresh loses unlocked ships, which take under a minute to place again. |
| "Ready" is final | Otherwise a player could unlock at the moment the opponent gets ready. Revisit if it annoys people. |
| Clicking works as well as dragging | Dragging is hard for some people, and [WCAG 2.5.7](https://www.w3.org/WAI/WCAG22/Understanding/dragging-movements) asks for an alternative. Both use the same placement logic. |
| Build dragging with pointer events, without a library | The built-in drag and drop leaves the dragged picture to the browser, which makes rotating mid-drag awkward. Libraries mostly solve sortable lists. |
| Make the random fleet in the browser | It is instant and reuses the rules needed for dragging. The server checks it like any other fleet. |
| Save each ship as a row: type, first cell and direction | The covered cells follow from those. The database can refuse duplicates, and later statistics can query them. |
| Save each fact as its own record and never change it | Ships, ready times and later shots are enough to replay a match. An event log would mean rebuilding the state for every page. |
| Run one file of example fleets against both the Ruby and TypeScript rules | The rules exist twice, and a test should fail if they ever disagree. |

## Defaults

Tried in the browser and kept:

- "Ready" in one tab locks the player's other tabs too, and drops any ships placed there.
- Escape cancels a move.
- To take a ship off the grid, drop it back on the tray, or select it and press "Remove".
- If the server refuses a fleet, the ships stay where they are and an error message appears.

Changed after trying them:

- "Placed" and "Ready" are green, and positions that don't fit are red. In black and white, good and bad positions looked too alike, because the dragged ship covers most of the crosses.

## Later plans this affects

| Plan | What it means |
|---|---|
| Shooting (step 5) | Save how a match ended. The page now assumes a resignation, because that is the only way. |
| Chat (step 6) | Two grids need about 910 pixels and a chat about 280 more, which is tight on a laptop. A sidebar that folds away, perhaps with tabs, is the first idea to try. |
| Match replay (V2) | Keep the fleets after the match, and number the shots. Rearranging ships before "Ready" isn't recorded. |
| Computer opponent (V2) | It will need a random fleet made in Ruby. Every player also belongs to a user today. |
| Turn time limits (V2) | Save when each player got ready and when each shot was fired. |
| Salvo (V3) | A turn can have several shots, so don't treat a shot's number as its turn. |
| Custom setups (V3) | Define the grid size and fleet once, in Ruby, and send them to the page. The database limits on positions and types would need a migration. |
| Manoeuvre (V3) | Record a move as a new fact, and leave the ship's first position unchanged. |
| Phones (V4) | Pointer events also cover touch, and clicking works as tapping. |

## Not included

- Shooting, which is step 5.
- Keeping unlocked ships after a refresh.
- Replays.
