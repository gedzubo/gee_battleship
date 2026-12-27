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
