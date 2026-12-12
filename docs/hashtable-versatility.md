# Hash-table versatility over the C ABI

## The shipped API and its limit

`abi_hash_table` maps `cstring → int64_t`. That is one concrete, safe
instantiation (`Map<string, int64>`) — re-usable for symbol tables and
name→ID/index/handle lookups, but it is not a generic container.

## The core constraint

A C ABI can carry only integers, floats, pointers and POD structs. There are no
generics, templates, or `any` over the wire. "Versatility" is therefore achieved
by picking one of a few well-known patterns.

## Patterns

### 1. `void*` values + a destroy callback (the canonical C answer)

GLib `GHashTable` style: the table stores raw pointers; `free_full(destroy)`
calls your destructor on the values still present. Maximum generality at the
cost of type safety (the consumer casts) and lifetime discipline.

→ implemented as **Case 02b** (`htp_*`).

### 2. Tagged-union value (a "variant")

```c
typedef enum { HT_I64, HT_F64, HT_STR, HT_PTR } ht_tag;
typedef struct { ht_tag tag; union { int64_t i; double d; const char* s; void* p; } as; } ht_value;
```

Type-tagged values passed by value — how dynamic runtimes represent values
internally. This touches C `union` layout, enum sizing and padding across the
ABI, so it is a distinct topic → **Case 02c**.

### 3. Byte blobs

`set_blob(key, data, len)` copies the bytes; `get_blob` returns `ptr + len`.
Stores any trivially-copyable type; the table owns the bytes.

### 4. Generalized keys

`void*` keys plus caller-supplied hash and equality callbacks
(`g_hash_table_new_full` / `uthash` style). Removes the "key is a C string"
assumption.

### 5. Nim generics emitting several fully-typed tables

One Nim template can emit `ht_i64_*`, `ht_f64_*`, `ht_str_*`, … — each fully
typed, with no `void*` on the consumer side. This is Nim's specific advantage:
C has no generics, and C++ templates hit the ABI wall described in
[`abi-research.md`](abi-research.md).

## Ownership matrix (for a `void*`-valued table)

| Operation | Ownership of the value |
|---|---|
| `set` | table takes custody (destroyed on `free_full`) |
| `del` | returned to the caller (free manually) |
| `free_full(destroy)` | `destroy` is called on every remaining value |
| `free` | table frees itself only; values left untouched |

> Case 02b (`htp_*`) is implemented; the ownership matrix above matches the shipped API.
