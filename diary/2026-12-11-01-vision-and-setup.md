# 01 — Vision & setup (2026-12-11)

## Context

The project started from this vision: a *FFI research* collection showing that
Nim, transcompiled to C, exposes an **ABI that can be relied upon**, and that
this same ABI can be consumed by C, C++, LuaJIT FFI, Python ctypes, and Nim
itself — from basic function/struct/pointer cases up to exporting a versatile
hash table.

## Key points & decisions

- **Architecture:** one pipeline, repeated per case:

  ```
  Nim source ──nim c --app:lib [--compileOnly]──▶ C ──gcc/clang──▶ libabi.so
                                                               │
            consumed via the same ABI by: C · C++ · LuaJIT FFI · ctypes · Nim
  ```

- **ABI contract** (written into `README.md`):
  1. every export uses `cdecl` + a stable C name (`{.exportc.}`);
  2. only C-compatible types cross the boundary (no `string`/`seq`/`ref`);
  3. memory ownership is explicit (`abi_free`, never the caller's allocator);
  4. booleans are `cint`, enums are `cint` with a C `typedef enum`;
  5. opaque handles are `ptr` to private structs;
  6. `abi_version()` for ABI-drift detection.

- **Scope decision:** *pipeline proof first* — build Case 01 in C + LuaJIT +
  ctypes to validate the Nim→C→`.so` flow, then expand.

## Outcome

Repo scaffolded: `config.mk` + `mk/common.mk` (shared build/run recipes), a
golden-output test harness (`scripts/test_all.sh`), and the first case.
