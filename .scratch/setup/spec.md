# Setup

Step 1 of [V1](../../docs/roadmap/v1.md): get every tool working, record why each is there, and publish the repo to GitHub. No game features.

**Done when** the repo is public on GitHub, CI passes, and a new visitor can follow the README to run the app.

## How we work

- Discuss each ticket before changing anything.
- Trade-offs worth keeping go in `docs/technical-notes.md`. ADRs are only for big decisions that are hard to reverse.
- Nothing is committed until every ticket is finished.

## Decisions

| Decision | Why |
|---|---|
| Pin Node 26 in `mise.toml` | Applies to this project only; other projects keep their own Node. |
| Vite replaces import maps | Import maps send files to the browser unchanged, so they can't handle `.vue` files. Keeping both would mean two JavaScript systems. |
| Frontend code lives in `app/frontend` | It is Vite Ruby's default folder, and it kept the new code apart from import maps during the move. |
| `bin/dev` uses Foreman | It starts Rails and Vite together, from `Procfile.dev`. |
| Remove `stimulus-rails`, keep `turbo-rails` | Stimulus runs only in the browser, so its npm package is enough. Turbo also has a Ruby half, for live updates. |
| Register Stimulus controllers by hand | Two lines per controller, and nothing happens out of sight. |
| Set up Inertia by hand, not with its installer | The installer adds Vue to the main layout. ADR 0001 keeps the Hotwire and Vue pages apart. |
| Leave Inertia's history encryption off | Browsers allow it only on HTTPS or localhost, so it would break for a second player on another device. |
| daisyUI, the `lofi` theme and Lucide icons | They work the same on both kinds of page. See `docs/design.md`. |
| Frontend tests live in `test/frontend` | All tests stay in one folder, and out of the folder Inertia reads pages from. |
| TypeScript 6, not 7 | `vue-tsc` 3.4.5 crashes on TypeScript 7.1. Tested 2026-12-26. |
| Add `vue-tsc`, ESLint, Prettier and Dependabot for npm | Vite doesn't check types. ESLint and Prettier do for the frontend what RuboCop does for Ruby. |
| Skip coverage, git hooks, factories and Pinia | Add them when there is a need. |
| Remove Kamal, Thruster, Docker, `image_processing` and `jbuilder` | Nothing uses them, and there are no plans to deploy. |
| Keep the generated `User` model | A user has an account; a player is a user in one match. See the glossary. |
| Letters down the side of the grid, numbers across the top | Matches the boxed game, like our fleet and placement rules. See `docs/design.md`. |
| Public repo, MIT license, AI files included | The project is an experiment, and the tickets show how decisions were made. |

## Workarounds to remove later

| Workaround | Where | Remove when |
|---|---|---|
| Resets Chrome between browser tests, and retries when a page is replaced mid-check, because Capybara 3.40 fails with Chrome 159 | `test/support/capybara_chrome_reset.rb` | A Capybara release fixes it |
| Forces newer versions of packages used by Vue Test Utils | `overrides` in `package.json` | `npm audit` passes without it |
| Pins `@iconify/tailwind4` to 1.0.6 | `package.json` | A newer version passes `npm audit` |
| Pins TypeScript to 6 | `package.json` | `vue-tsc` supports TypeScript 7 |

## Temporary examples

- `VueExamplesController` and its page go when the match page exists. `GameGrid.vue` stays.
- `RealTimeExamplesController`, `ExampleChannel`, `ExampleMessages` and `components/examples/` go when shooting and chat exist.
