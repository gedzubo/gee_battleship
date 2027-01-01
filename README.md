# Gee Battleship

[![CI](https://github.com/gedzubo/gee_battleship/actions/workflows/ci.yml/badge.svg)](https://github.com/gedzubo/gee_battleship/actions/workflows/ci.yml)

A two-player game of Battleship for the browser, built with Rails and Vue.

Two people on separate devices place their ships and take turns shooting until one fleet is sunk. They can chat while they play.

**Status:** early development. You can play a whole match, from inviting someone to sinking their fleet. Chat comes next.

![The opponent's grid with hits, misses and a sunk ship, under a banner that says "Your turn"](docs/images/shooting.png)

## Features

**Working now**

- Accounts with a username and password
- A lobby that shows who is online, updating live
- Invitations that you can accept, decline or cancel
- Matches between two players. You can resign, and see your finished matches.
- Placing ships by dragging, by clicking, with the keyboard or at random, then locking them when you're ready
- Taking turns to shoot, with hits, misses and sunk ships shown live. Both fleets are revealed at the end.
- A demo of messages appearing live in another browser window

**Planned for version 1**

- Chat during the match

Later versions may add a computer opponent, replays, rankings and a mobile version. See the [roadmap](#roadmap).

## Technology

| Area | Choice | Why |
|---|---|---|
| Backend | Ruby on Rails 8.1, SQLite | Rails covers most needs by itself, and SQLite needs no separate database server |
| Match page | Vue, TypeScript, Inertia | Dragging ships needs a lot of browser-side state. Inertia connects Vue to Rails without a separate API. |
| Other pages | Hotwire (Turbo and Stimulus) | Live pages with very little JavaScript |
| Live updates | Action Cable | WebSockets, built into Rails |
| Styling | Tailwind CSS, daisyUI, Lucide icons | Ready-made components that work on both kinds of page |
| Frontend build | Vite | Builds the Vue, TypeScript and CSS files, and updates the browser when you save |
| Tests | Minitest, Vitest, Capybara | Rails code, Vue components and full browser journeys |

## Running it

You need Ruby 4.0.10 and Node 26. With [mise](https://mise.jdx.dev), one command installs both:

```sh
mise install
```

Then, in the project folder:

```sh
bin/setup --skip-server  # install packages and prepare the database
bin/dev                  # start the app at http://localhost:3000
```

A new development database has two users to log in as. If yours is older, add them with `bin/rails db:seed`.

| Username | Password |
|---|---|
| `alice` | `quiet-harbour-42` |
| `bob` | `rusty-anchor-17` |

To play both sides, log in as one of them in a private window.

The app is made for desktop browsers and runs locally. It isn't deployed anywhere.

## Checks

```sh
bin/ci                 # run everything: style, types, security and all tests
bin/rails test         # Rails tests
bin/rails test:system  # browser tests (needs Chrome)
npm test               # Vue tests
npm run fix            # fix frontend style problems
```

GitHub Actions runs the same checks on every push to `main` and every pull request.

## How it's organised

Rails handles the pages, data and game rules. Most pages use Hotwire. The match page uses Vue, with its data sent by Rails through Inertia. [ADR 0001](docs/adr/0001-hotwire-by-default-vue-for-the-match-page.md) explains why there are two approaches.

| Where | What |
|---|---|
| `app/frontend/entrypoints/` | One JavaScript entry file for Hotwire pages and one for Vue pages |
| `app/frontend/controllers/` | Stimulus controllers |
| `app/frontend/pages/`, `components/` | Vue pages and components |
| `app/frontend/composables/` | Vue state and logic that components share |
| `app/channels/` | Action Cable channels |
| [GLOSSARY.md](GLOSSARY.md) | The terms used in the game and the code |
| [docs/design.md](docs/design.md) | How pages should look |
| [docs/technical-notes.md](docs/technical-notes.md) | How the main pieces fit together, and why |

## Roadmap

| Version | Theme | Highlights |
|---|---|---|
| [V1](docs/roadmap/v1.md) | A complete two-player game | Accounts, lobby, matches, chat |
| [V2](docs/roadmap/v2.md) | A game worth coming back to | Computer opponent, several open matches, replays, statistics |
| [V3](docs/roadmap/v3.md) | A full-fledged game | Game modes, special abilities, rankings, tournaments |
| [V4](docs/roadmap/v4.md) | On your phone | Touch controls, installable app, notifications |

Only V1 is a firm plan. Later versions are ideas that will change along the way.

## About this project

Gee Battleship is a personal project for trying out technologies in a real application rather than in isolated demos. It combines two approaches to the frontend, Hotwire and Vue with Inertia, and compares ways of handling live updates. The [technical notes](docs/technical-notes.md) cover the trade-offs.

It is also an experiment in AI-assisted development. I set the direction and make the product and design decisions, and use [Claude Code](https://claude.com/claude-code) with [Matt Pocock's engineering skills](https://github.com/mattpocock/skills) for planning and implementation. Specs, tickets and decisions are kept in the repo, under [`.scratch/`](.scratch/) and [`docs/`](docs/).

## License

[MIT](LICENSE)
