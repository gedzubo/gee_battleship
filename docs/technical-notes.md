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
