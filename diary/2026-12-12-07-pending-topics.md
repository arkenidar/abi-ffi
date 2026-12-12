# 07 — Pending topics (2026-12-12)

## Context

Agreement to *document later* the discussion topics that weren't yet written
into the repo. This list is the tracker.

## Pending topics

1. **Why the Nim→C ABI is reliable** — Nim's backend is C; the consumer sees a
   platform-standard C ABI, not a "Nim ABI".
2. **The three Nim ABI gotchas** — `{.exportc, dynlib.}`; `ptr UncheckedArray`;
   `{.bycopy.}` (see entry 02).
3. **C++ ABI vs C ABI** — `_GLIBCXX_USE_CXX11_ABI`, libstdc++/libc++/MSVC, C
   facade (see entry 05).
4. **Hash-table reusability & versatility** — generalization patterns +
   ownership matrix (see entry 06).
5. **C vs C++ vs Nim comparison** — the "Nim sweet spot" table (see entry 05).
6. **Small practical notes** — LuaJIT `int64`→`LL`; `NimMain` auto-init;
   allocator ownership.

## Done

- [x] Write [`docs/abi-research.md`](../docs/abi-research.md) (topics 1–3, 5)
- [x] Write [`docs/hashtable-versatility.md`](../docs/hashtable-versatility.md) (topic 4)
- [x] Fold topic 6 (LuaJIT `int64`→`LL`, `NimMain` auto-init, allocator
  ownership) into `docs/abi-research.md`
