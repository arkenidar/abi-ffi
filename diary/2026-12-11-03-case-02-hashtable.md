# 03 — Case 02: hash table (2026-12-11)

## Context

The flagship case: export a hash table from Nim over the C ABI, as an opaque
handle, consumed from C, LuaJIT and ctypes.

## Key points & decisions

- **Opaque handle + ownership:** `abi_hash_table*` wraps `Table[string, int64]`,
  allocated with `allocShared0`, freed by `ht_free` (`reset` the table field,
  then `deallocShared` the wrapper).
- **Master-module pattern:** `nimlib/src/libabi.nim` (`import abi, abi_hashtable`)
  is the library entry point, so multiple Nim modules aggregate into one
  `libabi.so`. Verified: all `abi_*` + `ht_*` symbols exported.
- **Deterministic iteration:** `ht_each` sorts keys ascending before calling the
  callback, so golden-output diffing is stable across languages.
- **Callbacks across the ABI:** `ht_each` uses a `cdecl` function pointer —
  C callback, LuaJIT `ffi.cast`, ctypes `CFUNCTYPE`.
- **LuaJIT gotcha:** `tostring()` on an `int64_t` cdata prints `2LL` (the `LL`
  suffix); use `tonumber()` for small values.

## Outcome

`make test` → **6/6 pass**. Committed as `77c6f37`.
