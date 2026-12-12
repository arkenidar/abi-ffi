# 02 — Case 01: pipeline proof (2026-12-11)

## Context

First implementation pass: a minimal library and three consumers (C, LuaJIT,
ctypes) proving the Nim→C→`libabi.so` flow end to end.

## Key points & findings

The pipeline worked, and surfaced **three Nim↔C ABI gotchas** that are the
highest-value research results so far:

1. **`{.exportc.}` alone does not export from a `.so`.** Nim emits
   `N_LIB_PRIVATE` (`visibility("hidden")`), so symbols appear in `nm` but not
   in the dynamic symbol table and can't be found by `dlsym`/`ffi.load`/ctypes.
   The fix is **`{.exportc, dynlib.}`** → `N_LIB_EXPORT` (default visibility).

2. **`ptr T` cannot be indexed (`arr[i]`) in Nim 2.x.** Use
   `ptr UncheckedArray[T]` — ABI-identical to C `T*`.

3. **Struct-by-value return needs `{.bycopy.}` on the type.** Verified in the
   generated C: `abi_point_new` is `Point abi_point_new(int, int)` (true
   by-value return, no hidden sret pointer).

## Outcome

`make test` → **3/3 pass**; `nm -D` lists all 14 `abi_*` symbols; transcompiled
C emitted to `build/generated_c/`. Committed as `5f1aad4`.
