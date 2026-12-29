## Working in this repo

- Prefix Ruby and Node commands with `mise exec --`, as in `mise exec -- bin/ci`. The shell's default Node is too old.
- Let formatters (`npm run fix`) finish before starting Rails tests. The tests build with Vite, and a file changing mid-build causes false errors.
- Before changing anything people see or click, read `docs/design.md`.
- Before changing live updates, online status, sessions or WebSockets, read `docs/technical-notes.md`.

## Agent skills

### Issue tracker

Issues and specs are local markdown files under `.scratch/<feature-slug>/`. See `docs/agents/issue-tracker.md`.

### Triage labels

The five default triage roles, recorded as a `Status:` line in each issue file. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: `GLOSSARY.md` and `docs/adr/` at the repo root. See `docs/agents/domain.md`.

## Building together

This project exists to explore technologies, so the user's understanding counts for more than finished features.

- **Before planning a step**, list the technologies and patterns that are new in it. Ask which ones the user knows and which to explore, then plan around the answer. Give Vue, and how it works with Rails through Inertia, the most room.
- **Before building a ticket**, explain what it achieves and which pattern it uses: the problem, how the pattern works, the alternatives, and where it goes in this code. Then ask one or two questions that check the explanation landed, such as "why does the server check the position again?", and wait for the answers.
- **When a new idea comes up**, or the user half-remembers one, explain it that fully too, even if we end up not using it.
- **After building a ticket**, walk through the code that matters most and ask what is still unclear. Start the next ticket once the user is happy with this one.
- **When a pull request is ready**, run the code review on it before it is merged.
- **When a problem isn't about the feature being built**, such as a setup, tooling or documentation fix, give it its own branch from `main` and its own pull request. If the feature can't continue without it, merge that one first.
