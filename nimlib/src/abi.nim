## abi.nim — Case 01: functions, structs and pointers exported over a stable C ABI.
##
## Contract (see include/abi.h):
##   * every export uses the cdecl calling convention ({.cdecl.})
##   * only C-compatible types cross the boundary (cint, cdouble, ptr, ...)
##   * memory allocated by this library is released only with abi_free
##   * booleans are cint (0/1)

import std/math

const ABI_VERSION = 1.cint

type Point {.exportc: "Point", bycopy.} = object
  x*: cint
  y*: cint

proc abi_version*(): cint {.exportc, dynlib, cdecl.} =
  ABI_VERSION

# ---- primitives -------------------------------------------------------------

proc abi_add*(a, b: cint): cint {.exportc, dynlib, cdecl.} =
  a + b

proc abi_sub*(a, b: cint): cint {.exportc, dynlib, cdecl.} =
  a - b

proc abi_mul*(a, b: cdouble): cdouble {.exportc, dynlib, cdecl.} =
  a * b

proc abi_is_even*(a: cint): cint {.exportc, dynlib, cdecl.} =
  if a mod 2 == 0: 1.cint else: 0.cint

# ---- Point ------------------------------------------------------------------

proc abi_point_new*(x, y: cint): Point {.exportc, dynlib, cdecl.} =
  Point(x: x, y: y)

proc abi_point_heap_new*(x, y: cint): ptr Point {.exportc, dynlib, cdecl.} =
  result = cast[ptr Point](alloc0(csize_t(sizeof(Point))))
  result.x = x
  result.y = y

proc abi_point_move*(p: ptr Point, dx, dy: cint) {.exportc, dynlib, cdecl.} =
  p.x += dx
  p.y += dy

proc abi_point_len*(p: ptr Point): cdouble {.exportc, dynlib, cdecl.} =
  let dx = cdouble(p.x)
  let dy = cdouble(p.y)
  sqrt(dx * dx + dy * dy)

proc abi_point_dot*(a, b: ptr Point): cint {.exportc, dynlib, cdecl.} =
  a.x * b.x + a.y * b.y

# ---- raw arrays -------------------------------------------------------------

proc abi_int_array_new*(n: cint): ptr UncheckedArray[cint] {.exportc, dynlib, cdecl.} =
  cast[ptr UncheckedArray[cint]](alloc0(csize_t(n) * csize_t(sizeof(cint))))

proc abi_int_array_fill*(arr: ptr UncheckedArray[cint], n, v: cint) {.exportc, dynlib, cdecl.} =
  for i in 0 ..< int(n):
    arr[i] = v

proc abi_int_array_sum*(arr: ptr UncheckedArray[cint], n: cint): cint {.exportc, dynlib, cdecl.} =
  for i in 0 ..< int(n):
    result += arr[i]

# ---- memory ownership -------------------------------------------------------

proc abi_free*(p: pointer) {.exportc, dynlib, cdecl.} =
  dealloc(p)
