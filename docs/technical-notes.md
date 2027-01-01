# Technical notes

How the main pieces fit together, and the trade-offs behind them. Bigger decisions have an ADR in `docs/adr/`.

## Vite instead of import maps

Import maps serve JavaScript unchanged, which suits Hotwire but can't handle Vue components or TypeScript. Vite builds both sides, so there is one frontend toolchain. The cost is a Node dependency in development and CI.

## Stimulus or Vue

- **Stimulus** adds behaviour to HTML rendered by Rails, such as opening a dialog.
- **Vue** renders from state. It's used where one action changes many parts of the page, such as the grid.

## Inertia instead of an API

Rails controllers name a Vue page and pass its data as props. Routing, sessions and authorisation stay in Rails, and there is no separate API to design or version.

## Live props or a channel

- **Live props** signal that data changed, and each client fetches its own copy. This suits shots, because each player may see different data and the server decides what to send.
- **A dedicated channel** pushes the message itself to every subscriber. This suits chat, where both players see the same text and an extra request per message adds nothing.

## Separate `User` and `Player`

A user has an account. A player is a user in a particular match. Keeping them apart leaves room for people who watch matches without playing.

## Usernames without email addresses

The Rails authentication generator identifies users by email address and includes password reset. We replaced the address with a username and removed the reset. V1 sends no email and isn't deployed, so an address would be personal data with no use. The cost is that a forgotten password can only be changed from the Rails console. Password reset would need email addresses first.

SQLite's `NOCASE` collation makes the username column ignore case, both in lookups and in the unique index. It only covers A–Z, which is why usernames are limited to those letters, digits and underscores.

## Live connections belong to sessions

The generator identifies each WebSocket connection by user. We identify it by session, meaning one login in one browser. An open connection doesn't notice a logout by itself, so ending a session closes its connections. Closing them by user would also disconnect that person's other devices.

Channels get the user through the session, with `current_user`.

## Knowing who is online

A user is online while at least one of their connections counts. Each open page has a row in `live_connections` with the time when it stops counting:

- **While the page is open**, the server asks every 10 seconds whether it is still there. Each reply moves the time to 25 seconds from then.
- **When the page closes**, the time moves to 5 seconds from then. That is long enough to refresh or change page without appearing to leave.
- **After a logout**, the session's rows are deleted immediately.

The heartbeat goes both ways because Action Cable's own ping only tells the browser that the server is there. The server may never hear about a lost network or a sleeping laptop. The browser replies to a message instead of using a timer, because browsers slow down timers in background tabs.

Nothing happens by itself when a row expires, so every open page's connection checks for expired rows every 2 seconds. Pages that show who is online are always connected, so no background job is needed. The cost is a small, regular load on the database for each open page.

Browsers can keep a page for the Back button with its WebSocket still open. The heartbeat therefore stops when the user leaves a page, and starts again if they return to it. It names the session the page was made for, so a page from before someone else logged in shows "You have logged out" instead.

## Lobbies fetch themselves again

Every user's lobby is different, so Rails only signals that something changed. Each browser then fetches its own copy, and Turbo changes just the parts that differ. Live props work in the same way on the match page.

A signal can arrive at a bad moment in three ways, and all are covered:

- **While a page is loading or disconnected**, it hears nothing. Each new subscription therefore gets one extra signal.
- **While a page is already refreshing**, Turbo ignores further signals.
- **While a form is being sent**, refreshing would cancel the form, and the user would never see its answer. Logging out could then end on the welcome page, without a message.

In the last two cases, `app/frontend/lib/refresh.js` makes the signal wait until the page or form has finished.

## Placing ships

Vue stores only a few facts: where the placed ships are, which ship is held, and which cell the user points at. The covered cells, whether a position fits and whether the fleet is complete are all computed from those, so they can't disagree. This lives in `usePlacement`, and `useDrag` follows the pointer without knowing about ships. Clicking and dragging therefore share one set of rules.

Dragging uses pointer events. A few details matter:

- **The listeners are on the window**, because the pointer soon leaves the ship it pressed.
- **An invisible layer covers the page during a drag.** Without it, letting go could also click whatever is under the pointer.
- **The contents of a cell ignore the pointer.** If the element that was pressed is replaced before the release, the browser drops the click.
- **Ships turn off `touch-action`.** Otherwise the browser takes over a finger's movement to scroll the page.
- **The target is worked out again when the page scrolls**, because the grid moves under a pointer that stays still.

## The placement rules exist twice

`app/frontend/lib/fleet.ts` answers instantly while a ship is dragged. `app/models/fleet.rb` checks the finished fleet again, because anyone can send a request without using the page. Asking the server about every position would avoid the second copy, but dragging would lag.

Both are tested with `test/fixtures/files/fleets.json`, so a test fails if they disagree. The grid size and the ships are defined only in Ruby and sent to the page.

## Keeping fleets secret

While a match is open, the page gets its own player's ships and the opponent's sunk ones. Before shooting starts, the opponent's page learns that a player is ready, and nothing more. Once the match is over, both pages get both fleets. When a player gets ready, the live update says only that something changed, and each browser then asks Rails for its own version.

A locked fleet never changes. The ships and the time are saved together while the match is locked, so a second attempt or a resignation at the same moment can't leave half a fleet.

## Turns and results are worked out, not saved

The database has only the facts: who shoots first, and each shot's number, shooter and cell. Whose turn it is, whether a shot hit and which ships are sunk all follow from those and the ships, so they can't disagree. The rules are in `app/models/match.rb` and `app/models/fleet.rb`. With at most 200 shots in a match, working them out each time costs little.

The result is the exception. Who won and how the match ended are saved with the last shot, because a resignation can't be worked out from the shots, and the lobby needs the result of every match.

A shot is checked and saved while the match is locked. Unique indexes on the shot's number and on the shooter's cell would still refuse a duplicate if the lock were ever missed.

## The browser can't guess a shot's result

Inertia can show the expected result of a request before Rails answers. That doesn't work for shots, because the browser doesn't know where the opponent's ships are. The page only marks the chosen cell and blocks further shots until the answer arrives.

## Live props that belong together

Inertia refreshes each live prop at most once a second by default. That suits data that changes constantly, but on the match page it could show the result up to a second before the shot that caused it. The match's props therefore have no such limit, and turns already keep the updates few.

Inertia also stops refreshing in a browser tab that is out of sight. That is turned off too, so that the tab's title can say "Your turn".

The last shot sends one signal, for the result. The shots and the fleets listen to it too, so the page fetches all of them together.
