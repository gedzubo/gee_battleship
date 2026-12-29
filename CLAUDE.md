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
