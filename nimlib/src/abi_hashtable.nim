## abi_hashtable.nim — Case 02: an opaque hash-table handle exported over the C ABI.
##
## The handle is an opaque pointer; C consumers only ever see the incomplete type
## `struct abi_hash_table`. Keys are NUL-terminated C strings, values are int64.
## Iteration (ht_each) visits entries in ascending key order for determinism.

import std/algorithm
import std/tables

type
  HashTableObj = object
    t: Table[string, int64]

  ht_visit_fn* = proc(key: cstring, val: int64, userdata: pointer) {.cdecl.}

proc ht_new*(): ptr HashTableObj {.exportc, dynlib, cdecl.} =
  result = cast[ptr HashTableObj](allocShared0(csize_t(sizeof(HashTableObj))))
  result.t = initTable[string, int64]()

proc ht_free*(ht: ptr HashTableObj) {.exportc, dynlib, cdecl.} =
  if ht != nil:
    reset(ht.t)
    deallocShared(ht)

proc ht_set*(ht: ptr HashTableObj, key: cstring, val: int64) {.exportc, dynlib, cdecl.} =
  ht.t[$key] = val

proc ht_get*(ht: ptr HashTableObj, key: cstring): int64 {.exportc, dynlib, cdecl.} =
  ht.t.getOrDefault($key, 0)

proc ht_has*(ht: ptr HashTableObj, key: cstring): cint {.exportc, dynlib, cdecl.} =
  if ht.t.hasKey($key): 1.cint else: 0.cint

proc ht_del*(ht: ptr HashTableObj, key: cstring) {.exportc, dynlib, cdecl.} =
  ht.t.del($key)

proc ht_len*(ht: ptr HashTableObj): cint {.exportc, dynlib, cdecl.} =
  ht.t.len.cint

proc ht_each*(ht: ptr HashTableObj, fn: ht_visit_fn, userdata: pointer) {.exportc, dynlib, cdecl.} =
  var keys = newSeq[string]()
  for k in ht.t.keys:
    keys.add(k)
  sort(keys)
  for k in keys:
    fn(k.cstring, ht.t[k], userdata)
