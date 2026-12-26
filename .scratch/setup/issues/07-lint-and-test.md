# Add frontend linting and tests

Status: resolved
Blocked by: 06

## Why

Gives the frontend the same safety net as the Ruby code.

## Done when

- [x] ESLint and Prettier pass
- [x] Vitest runs one component test using Vue Test Utils

## Comments

`package.json` has an `overrides` section. Vue Test Utils 2.6.0 brings in old versions of `glob`, `editorconfig` and `minimatch` with known security problems, so it forces newer ones. Remove it once `npm audit` passes without it (checked 2026-12-26).
