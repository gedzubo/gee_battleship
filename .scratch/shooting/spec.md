# Shooting

Step 5 of [V1](../../docs/roadmap/v1.md): players take turns shooting until one fleet is sunk.

**Done when** two people in separate browsers can play from locked fleets to a sunk fleet, seeing every shot live, and both can look at the finished match afterwards.

## What people see

```
Match against Bob                      [Resign]

┌────────────────────────────────────────────┐
│ ⌖ Your turn                                │
│   Bob shot at B7 and hit your Cruiser.     │
└────────────────────────────────────────────┘

Bob's grid
    1 2 3 4 5 6 7 8 9 10
  A . . • . . . . . . .
  B . X X . . . . . . .
  ...
Ships left: Carrier, Battleship, ...            (space for chat,
                                                 in step 6)
Your grid
    1 2 3 4 5 6 7 8 9 10
  A . . . . . . . . . .
  B . ■ X ■ ■ . . • . .
  ...
Ships left: Carrier, Battleship, ...
```

- **When both fleets are locked**, one player is picked at random to shoot first.
- **To shoot**, click a cell on the opponent's grid, or move to it with the arrow keys and press Enter. Play then passes to the opponent, whether it hit or missed.
- **Every shot stays visible**: a dot for a miss, a white cross on black for a hit. A cell can't be shot at twice.
- **A hit doesn't say which ship it was.** When a ship sinks, its name and position appear.
- **A list under each grid** shows which ships are left.
- **Whose turn it is** shows in a banner above the grids, in the browser tab's title, and by fading the opponent's grid while waiting.
- **The latest shot** on each grid has a mark in each corner of its cell, and the banner describes it: "Bob shot at B7 and hit your Cruiser."
- **When the match ends**, the page says who won and how, and both grids stay with every ship shown.

## Decisions

| Decision | Why |
|---|---|
| Stack the grids, with the opponent's on top | It leaves the side of the page free for chat. Side by side shows both without scrolling, but with chat it needs about 1,250 pixels. Revisit if scrolling gets tiring. |
| Shoot with one click | A match can take over 50 shots each, and the cells are large enough for a mouse. V4 plans a confirmation for phones. |
| Show where a sunk ship was, not only its name | Ships may touch, so a name alone can leave it unclear which hits belong to it. |
| Refuse a second shot at the same cell, without using up the turn | It is never a useful move, only a mistake. |
| Save who shoots first and each shot, and work out the rest | Turns, hits and sunk ships can't disagree with the shots. At most 200 shots is little to recalculate. |
| Number the shots within a match | The order is needed for the latest shot and for replays. A unique index also refuses two shots at the same moment. |
| Show the status in a banner that turns black on your turn, stays in view and moves briefly when it changes | As a plain line of text, a change was easy to miss. A scoreboard would repeat the lists of ships, and a headline without a box stands out less. |
| Mark the latest shot with corners inside the cell | A border around it covered the neighbouring cells, and looked like the cell being pointed at. |
| Save how a match ended | Time limits (V2) will add another way. |
| Show a shot's result only after Rails answers | The browser doesn't know where the ships are, so it can't show a hit or miss early. |
| Reveal both fleets once the match is over | The loser wants to know where the last ships were. Until then, unsunk ships are never sent. |

## Defaults

To try in the browser:

- After a click, the cell keeps its thick border and nothing else can be shot at until Rails answers.
- If a shot is refused, for example after shooting from another tab, the page updates and says why.
- A player can shoot while the opponent is offline.
- After a resignation during placement, a fleet that was already locked is revealed. There is no grid for a fleet that wasn't.

## Not included

- Chat, which is step 6.
- Sounds, effects for hits and sinkings, replays and time limits, which are V2.
