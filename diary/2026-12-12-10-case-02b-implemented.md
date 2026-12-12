# 10 — Case 02b implemented (2026-12-12)

## Context

Implement the versatile hash table: a pointer-valued table (`htp_*`) with a
destroy callback.

## Key points

- Added `abi_ptr_table` (wraps `Table[string, pointer]`) to `abi_hashtable.nim`.
- API: `htp_new/free/free_full/set/get/has/del/len/each` + `ht_destroy_fn` /
  `htp_visit_fn` callbacks.
- Ownership contract (now documented in `abi.h`): `htp_del` returns ownership to
  the caller; `htp_free_full(destroy)` destroys remaining values; `htp_free`
  leaves values untouched.
- Consumers in C, LuaJIT and ctypes store `int*` values (malloc), free one
  manually after `htp_del`, and let `htp_free_full` free the rest — asserting
  `freed=2`.

## Outcome

`make test` → 9/9 pass. Committed and pushed.
