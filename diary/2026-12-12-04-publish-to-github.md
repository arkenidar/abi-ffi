# 04 — Publishing to GitHub (2026-12-12)

## Context

Publish the repository to GitHub.

## Key points

- `gh` CLI was already authenticated as `arkenidar` (scopes: `gist`,
  `read:org`, `repo`, `workflow`).
- Created **public** repo `arkenidar/abi-ffi`, set `origin`, pushed `main`.

## Outcome

Live at <https://github.com/arkenidar/abi-ffi>. `main` tracks `origin/main`.
`.gitignore` correctly excludes `build/`, `*.so`, `*.o`, `__pycache__`.
