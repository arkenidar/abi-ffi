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

# ---- pointer-valued table (versatile) ---------------------------------------

type
  PtrTableObj = object
    t: Table[string, pointer]

  ht_destroy_fn* = proc(value: pointer) {.cdecl.}
  htp_visit_fn* = proc(key: cstring, value: pointer, userdata: pointer) {.cdecl.}

proc htp_new*(): ptr PtrTableObj {.exportc, dynlib, cdecl.} =
  result = cast[ptr PtrTableObj](allocShared0(csize_t(sizeof(PtrTableObj))))
  result.t = initTable[string, pointer]()

proc htp_free*(pt: ptr PtrTableObj) {.exportc, dynlib, cdecl.} =
  if pt != nil:
    reset(pt.t)
    deallocShared(pt)

proc htp_free_full*(pt: ptr PtrTableObj, destroy: ht_destroy_fn) {.exportc, dynlib, cdecl.} =
  if pt != nil:
    if destroy != nil:
      for v in pt.t.values:
        destroy(v)
    reset(pt.t)
    deallocShared(pt)

proc htp_set*(pt: ptr PtrTableObj, key: cstring, value: pointer) {.exportc, dynlib, cdecl.} =
  pt.t[$key] = value

proc htp_get*(pt: ptr PtrTableObj, key: cstring): pointer {.exportc, dynlib, cdecl.} =
  pt.t.getOrDefault($key, nil)

proc htp_has*(pt: ptr PtrTableObj, key: cstring): cint {.exportc, dynlib, cdecl.} =
  if pt.t.hasKey($key): 1.cint else: 0.cint

proc htp_del*(pt: ptr PtrTableObj, key: cstring) {.exportc, dynlib, cdecl.} =
  pt.t.del($key)

proc htp_len*(pt: ptr PtrTableObj): cint {.exportc, dynlib, cdecl.} =
  pt.t.len.cint

proc htp_each*(pt: ptr PtrTableObj, fn: htp_visit_fn, userdata: pointer) {.exportc, dynlib, cdecl.} =
  var keys = newSeq[string]()
  for k in pt.t.keys:
    keys.add(k)
  sort(keys)
  for k in keys:
    fn(k.cstring, pt.t[k], userdata)
