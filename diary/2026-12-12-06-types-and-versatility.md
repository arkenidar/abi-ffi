# 06 — Types & versatility (2026-12-12)

## Context

Question: is `ht_set(abi_hash_table*, const char*, int64_t)` limited to integer
values? Is it really re-usable?

## Key points

- As shipped, `ht_*` is `cstring → int64_t` only — one concrete, safe
  instantiation (`Map<string, int64>`), re-usable for symbol tables / name→ID
  lookups, but not yet "versatile".
- **The core constraint:** a C ABI can only carry integers, floats, pointers and
  POD structs — no generics over the wire.
- **Generalization patterns** for a versatile C-ABI hash table:
  1. `void*` values + a destroy callback (GLib `GHashTable` style) — the
     canonical answer;
  2. tagged-union value (`{ tag; union {...} }`) passed by value;
  3. byte blobs (`void* data, size_t len`, table copies);
  4. generalized keys: `void*` + hash/equality callbacks;
  5. Nim generics emitting several fully-typed tables (no `void*` on the
     consumer side).
- Verdict: re-usable as-is for `string→int`; to earn "versatile" it should grow
  the `void*` + destroy variant (kept alongside the typed `int64` default).

## Outcome

Became the plan for **Case 02b** (see entry 08).
