"""Case 02b consumer: pointer-valued hash table with a destroy callback."""
import ctypes
import os

here = os.path.dirname(os.path.abspath(__file__))
lib_path = os.path.abspath(os.path.join(here, "..", "..", "..", "build", "libabi.so"))
abi = ctypes.CDLL(lib_path)

libc = ctypes.CDLL("libc.so.6")
libc.malloc.restype = ctypes.c_void_p
libc.malloc.argtypes = [ctypes.c_size_t]
libc.free.argtypes = [ctypes.c_void_p]
libc.free.restype = None


class abi_ptr_table(ctypes.Structure):
    pass  # opaque handle


HT_DESTROY = ctypes.CFUNCTYPE(None, ctypes.c_void_p)
HT_PTR_VISIT = ctypes.CFUNCTYPE(None, ctypes.c_char_p, ctypes.c_void_p, ctypes.c_void_p)

abi.htp_new.restype = ctypes.POINTER(abi_ptr_table)
abi.htp_free.argtypes = [ctypes.POINTER(abi_ptr_table)]
abi.htp_free.restype = None
abi.htp_free_full.argtypes = [ctypes.POINTER(abi_ptr_table), HT_DESTROY]
abi.htp_free_full.restype = None
abi.htp_set.argtypes = [ctypes.POINTER(abi_ptr_table), ctypes.c_char_p, ctypes.c_void_p]
abi.htp_set.restype = None
abi.htp_get.argtypes = [ctypes.POINTER(abi_ptr_table), ctypes.c_char_p]
abi.htp_get.restype = ctypes.c_void_p
abi.htp_has.argtypes = [ctypes.POINTER(abi_ptr_table), ctypes.c_char_p]
abi.htp_has.restype = ctypes.c_int
abi.htp_del.argtypes = [ctypes.POINTER(abi_ptr_table), ctypes.c_char_p]
abi.htp_del.restype = None
abi.htp_len.argtypes = [ctypes.POINTER(abi_ptr_table)]
abi.htp_len.restype = ctypes.c_int
abi.htp_each.argtypes = [ctypes.POINTER(abi_ptr_table), HT_PTR_VISIT, ctypes.c_void_p]
abi.htp_each.restype = None


def newint(n):
    p = libc.malloc(ctypes.sizeof(ctypes.c_int))
    ctypes.cast(p, ctypes.POINTER(ctypes.c_int))[0] = n
    return p


freed = 0


def destroy(value):
    global freed
    freed += 1
    libc.free(value)


destroy_cb = HT_DESTROY(destroy)

pt = abi.htp_new()

abi.htp_set(pt, b"alpha", newint(42))
abi.htp_set(pt, b"beta", newint(99))
abi.htp_set(pt, b"gamma", newint(7))
print(f"len={abi.htp_len(pt)}")

print(f"get(beta)={ctypes.cast(abi.htp_get(pt, b'beta'), ctypes.POINTER(ctypes.c_int))[0]}")
print(f"has(delta)={abi.htp_has(pt, b'delta')}")

c = abi.htp_get(pt, b"gamma")
abi.htp_del(pt, b"gamma")
libc.free(c)  # ownership returned to the caller
print(f"len={abi.htp_len(pt)}")

print("each:")


def visit(key, value, userdata):
    print(f"{key.decode()}={ctypes.cast(value, ctypes.POINTER(ctypes.c_int))[0]}")


visit_cb = HT_PTR_VISIT(visit)
abi.htp_each(pt, visit_cb, None)

abi.htp_free_full(pt, destroy_cb)  # frees alpha + beta
print(f"freed={freed}")
