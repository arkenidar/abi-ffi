# ABI research notes

## Why the Nim→C ABI is reliable

Nim's primary backend is C. `nim c --app:lib` does **not** produce a "Nim ABI":
it generates C source (inspect it via `--compileOnly` → `build/generated_c/`),
then compiles that C with the platform compiler (gcc/clang) into a shared
library.

The result is a genuine, platform-standard **C ABI** — the same ABI a
hand-written C library exposes:

* the calling convention is the platform's C convention (`cdecl` / SysV /
  AAPCS), not anything Nim-specific;
* symbols are plain C symbols (no mangling), thanks to `{.exportc.}`;
* struct layout follows C rules (for `{.exportc, bycopy.}` objects with
  C-compatible fields).

Therefore any language/runtime that can call C can consume it — C, C++, LuaJIT
FFI, Python ctypes, and more — with no glue layer.

## The three Nim ABI gotchas (learned building Case 01)

These are the non-obvious rules that make the "reliable ABI" claim practical.
All were hit and verified while building this repository.

### 1. `{.exportc.}` alone does not export from a shared library

Nim emits `N_LIB_PRIVATE` = `__attribute__((visibility("hidden")))` for a bare
`{.exportc.}` proc. The symbol exists in the object (visible in `nm`), but it is
absent from `.dynsym`, so `dlsym`, LuaJIT's `ffi.load`, and ctypes cannot resolve
it at load time.

```nim
# WRONG — N_LIB_PRIVATE (hidden): invisible to the dynamic linker
proc add*(a, b: cint): cint {.exportc, cdecl.} = a + b

# RIGHT — N_LIB_EXPORT (default visibility): actually exported from the .so
proc add*(a, b: cint): cint {.exportc, dynlib, cdecl.} = a + b
```

**Rule:** for library symbols, always write `{.exportc, dynlib, cdecl.}`.

### 2. `ptr T` cannot be indexed (`p[i]`) in Nim 2.x

Nim 2.x restricted `[]` on raw pointers. Use `ptr UncheckedArray[T]`, which is
ABI-identical to C `T*` — it is only a Nim-side marker that indexing is allowed.

```nim
# WRONG — Nim 2.x: type mismatch on arr[i]
proc sum(arr: ptr cint, n: cint): cint =
  for i in 0 ..< n:
    result += arr[i]

# RIGHT — same C signature (int*, int), indexing allowed
proc sum(arr: ptr UncheckedArray[cint], n: cint): cint =
  for i in 0 ..< int(n):
    result += arr[i]
```

### 3. Struct-by-value return needs `{.bycopy.}` on the type

Without `{.bycopy.}`, Nim may return an object through a hidden result pointer
(sret), which mismatches C's convention of returning small structs in registers.

```nim
type Point {.exportc: "Point", bycopy.} = object
  x*, y*: cint

# Verified in the generated C:
#   N_LIB_EXPORT N_CDECL(Point, abi_point_new)(int x, int y)
proc abi_point_new*(x, y: cint): Point {.exportc, dynlib, cdecl.} =
  Point(x: x, y: y)
```

## C++ ABI vs C ABI

* The **C ABI** is defined by the platform (SysV x86-64, ARM AAPCS, …) and is
  stable and universal. That is why every FFI mechanism (LuaJIT FFI, ctypes,
  JNI, …) is C-ABI based.
* The **C++ ABI** is not standardized by ISO. On Linux it is the de-facto
  Itanium ABI (gcc and clang agree on mangling); on Windows it is MSVC — and
  neither pins the layout of standard-library types.
* Standard-library types have implementation-defined, version-dependent layout:
  libstdc++ vs libc++ vs MSVC all differ. The canonical proof is
  `_GLIBCXX_USE_CXX11_ABI`: GCC ships **two** incompatible in-memory layouts for
  `std::string`/`std::list` (copy-on-write → SSO), selected by a macro, so a
  library and its consumer must agree or the ABI breaks.
* Consequence: C++'s rich standard data structures cannot safely cross a library
  boundary unless both sides use the same compiler + standard library + version.
  For reuse, C++ must deliberately fall back to a C facade — `extern "C"`,
  opaque pointers, POD structs, and no `std::` types at the boundary.

That C facade is **the same discipline** this Nim library applies.

## C vs C++ vs Nim

| | data structures / stdlib | ABI for cross-language reuse |
|---|---|---|
| C | minimal (no hash table) | excellent — the universal ABI |
| C++ | rich (`std::map`, `unordered_map`, …) | fragile — needs a hand-written C facade |
| Nim | rich (`tables`, `seq`, `string`, …) | excellent — compiles to C, emits a plain C ABI |

Nim gets both sides at once: high-level data structures *and* a stable C ABI,
because its backend is C.

## Small practical notes

* **LuaJIT `tostring()` on `int64_t`** appends the `LL` suffix (`2LL`); use
  `tonumber()` for small values (mind the 2^53 precision limit).
* **`NimMain` self-initializes** via a constructor when the shared library is
  loaded (`dlopen`), so consumers need no explicit init call.
* **Allocator ownership:** release library-allocated memory with `abi_free` /
  `ht_free`, never the caller's `free()` (the library uses its own allocator).
