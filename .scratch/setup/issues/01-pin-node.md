# Pin Node 26

Status: resolved

## Why

Vite, and every frontend tool after it, runs on Node. The system Node is 18, which is too old for them.

## Done when

- [x] `mise.toml` pins Node 26
- [x] `node -v` prints 26.x inside the project
- [x] Node outside the project is unchanged
- [x] `~/.npm` has no files owned by `root`
