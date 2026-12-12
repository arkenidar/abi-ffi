# 05 — ABI reusability (2026-12-12)

## Context

Question: is a Nim-exported hash table "on par with" a C library exporting one,
and is the claim that "the C++ ABI doesn't allow as much as the C ABI" correct?

## Key points

- **On par — yes, at the boundary.** `nim c --app:lib` generates C that
  gcc/clang compiles, so a C99 consumer sees a genuine C ABI (opaque pointer +
  `cdecl` functions), indistinguishable from a hand-written C lib (GLib
  `GHashTable`, `uthash`, `khash`).
- **Two honest caveats:** (1) a heavier runtime footprint (ORC + `NimMain`
  auto-init); (2) allocator ownership (`ht_free`/`abi_free`, never `free()`).
- **Bonus asymmetry:** C99 has *no* hash table in its standard library, so this
  genuinely fills a gap for C99 consumers.
- **C++ ABI — confirmed, with the right framing:** the C ABI is stable and
  universal; the C++ ABI is fragile and toolchain-specific for non-trivial
  types (no standard ABI; `std::` layout unstable — `_GLIBCXX_USE_CXX11_ABI`
  is the canonical proof; libstdc++/libc++/MSVC all differ). Hence C++ must fall
  back to a C facade (`extern "C"` + opaque pointers) for reuse.
- **Nim sweet spot:** rich standard library *and* a stable C ABI — because its
  backend is C.

| | data structures / stdlib | ABI for cross-language reuse |
|---|---|---|
| C | minimal (no hash table) | excellent, universal |
| C++ | rich | fragile — needs a C facade |
| Nim | rich | excellent — compiles to C |
