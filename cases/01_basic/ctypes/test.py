"""Case 01 consumer: exercise the abi library via Python ctypes."""
import ctypes
import os

here = os.path.dirname(os.path.abspath(__file__))
lib_path = os.path.abspath(os.path.join(here, "..", "..", "..", "build", "libabi.so"))
abi = ctypes.CDLL(lib_path)


class Point(ctypes.Structure):
    _fields_ = [("x", ctypes.c_int), ("y", ctypes.c_int)]


# primitives
abi.abi_version.restype = ctypes.c_int
abi.abi_add.argtypes = [ctypes.c_int, ctypes.c_int]
abi.abi_add.restype = ctypes.c_int
abi.abi_sub.argtypes = [ctypes.c_int, ctypes.c_int]
abi.abi_sub.restype = ctypes.c_int
abi.abi_mul.argtypes = [ctypes.c_double, ctypes.c_double]
abi.abi_mul.restype = ctypes.c_double
abi.abi_is_even.argtypes = [ctypes.c_int]
abi.abi_is_even.restype = ctypes.c_int

# Point
abi.abi_point_new.argtypes = [ctypes.c_int, ctypes.c_int]
abi.abi_point_new.restype = Point
abi.abi_point_heap_new.argtypes = [ctypes.c_int, ctypes.c_int]
abi.abi_point_heap_new.restype = ctypes.POINTER(Point)
abi.abi_point_move.argtypes = [ctypes.POINTER(Point), ctypes.c_int, ctypes.c_int]
abi.abi_point_move.restype = None
abi.abi_point_len.argtypes = [ctypes.POINTER(Point)]
abi.abi_point_len.restype = ctypes.c_double
abi.abi_point_dot.argtypes = [ctypes.POINTER(Point), ctypes.POINTER(Point)]
abi.abi_point_dot.restype = ctypes.c_int

# arrays
abi.abi_int_array_new.argtypes = [ctypes.c_int]
abi.abi_int_array_new.restype = ctypes.POINTER(ctypes.c_int)
abi.abi_int_array_fill.argtypes = [ctypes.POINTER(ctypes.c_int), ctypes.c_int, ctypes.c_int]
abi.abi_int_array_fill.restype = None
abi.abi_int_array_sum.argtypes = [ctypes.POINTER(ctypes.c_int), ctypes.c_int]
abi.abi_int_array_sum.restype = ctypes.c_int

# memory
abi.abi_free.argtypes = [ctypes.c_void_p]
abi.abi_free.restype = None


print(f"version={abi.abi_version()}")
print(f"add={abi.abi_add(2, 3)}")
print(f"sub={abi.abi_sub(7, 2)}")
print(f"mul={abi.abi_mul(2.5, 4.0):.1f}")
print(f"is_even(4)={abi.abi_is_even(4)}")
print(f"is_even(5)={abi.abi_is_even(5)}")

p = abi.abi_point_new(3, 4)
print(f"point=({p.x},{p.y})")
print(f"point_len={abi.abi_point_len(ctypes.byref(p)):.1f}")
abi.abi_point_move(ctypes.byref(p), 1, 2)
print(f"moved=({p.x},{p.y})")

q = abi.abi_point_heap_new(5, 6)
print(f"heap_point=({q.contents.x},{q.contents.y})")
print(f"dot={abi.abi_point_dot(ctypes.byref(p), q)}")
abi.abi_free(q)

arr = abi.abi_int_array_new(4)
abi.abi_int_array_fill(arr, 4, 7)
print(f"array_sum={abi.abi_int_array_sum(arr, 4)}")
abi.abi_free(arr)
