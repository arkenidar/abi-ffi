# abi-ffi

FFI research: **Nim → C → a stable ABI**, consumed by C, C++, LuaJIT FFI and
Python ctypes (and, later, by Nim itself over the same ABI).

The point of this repository is to prove that Nim can be transcompiled to C and
that the resulting shared library exposes an ABI that can be relied upon from
multiple foreign runtimes, with no per-language glue in the library itself.

## Architecture

```
Nim source ──nim c --app:lib [--compileOnly]──▶ C ──gcc/clang──▶ libabi.so
                                                               │
          consumed via the same ABI by:  C · C++ · LuaJIT FFI · ctypes · Nim
```

* `nimlib/src/*.nim` — the single source of truth (Nim).
* `include/abi.h` — the canonical C header declaring that ABI.
* `build/generated_c/` — the transcompiled C, produced by `--compileOnly`
  (an inspectable research artifact).
* `cases/NN_*/` — one directory per "case", each with one consumer per language.

## ABI contract (the rules that make the ABI reliable)

1. Every export uses the **cdecl** calling convention and a stable C name
   (`{.exportc.}`).
2. Only **C-compatible types** cross the boundary: `cint`, `cdouble`, `cstring`,
   `ptr`, and `{.exportc.}` structs whose fields are C-compatible. No Nim
   `string`/`seq`/`ref` ever crosses.
3. **Memory ownership is explicit**: whatever the library allocates is released
   only by the library (`abi_free`), never by the caller's allocator.
4. **Booleans are `cint` (0/1)**; enums are `cint` with a C `typedef enum`.
5. Opaque handles are `ptr` to private structs (incomplete types in C).
6. `abi_version()` returns a monotonic int so consumers can detect ABI drift.

## Documentation

* [`docs/abi-research.md`](docs/abi-research.md) — why the Nim→C ABI is
  reliable, the three Nim ABI gotchas, and C++ ABI vs C ABI.
* [`docs/hashtable-versatility.md`](docs/hashtable-versatility.md) — how to make
  the hash table versatile over a C ABI.
* [`diary/`](diary/) — chronological archive of design discussions & decisions.

## Requirements

* Nim (tested on 2.4.2), gcc or clang, LuaJIT, Python 3, GNU Make.

## Build & test

```sh
make              # build libabi.so
make generated-c  # also emit the transcompiled C into build/generated_c/
make test         # build everything and run all consumers against golden output
make clean
```

Per case:

```sh
make -C nimlib all                 # build the library
make -C cases/01_basic build       # compile the C consumer
make -C cases/01_basic run         # run C + LuaJIT + ctypes consumers
```

## Status / roadmap

* ✅ Case 01 — functions, structs, pointers (C, LuaJIT, ctypes) — *pipeline proof*
* ✅ Case 02 — hashtable (opaque handle + ownership + iteration) (C, LuaJIT, ctypes) — *flagship*
* ✅ Case 02b — hashtable: pointer values + destroy callback (C, LuaJIT, ctypes)
* ⬜ Case 03 — strings & memory ownership
* ⬜ Case 04 — callbacks (function pointers, both directions)
* ⬜ Case 05 — enums & error codes / out-parameters
* ⬜ C++ and Nim consumers (same ABI)

## Diary

A chronological archive of the design discussions and decisions lives in
[`diary/`](diary/).

