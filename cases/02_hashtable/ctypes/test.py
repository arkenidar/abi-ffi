"""Case 02 consumer: exercise the opaque hash-table handle via Python ctypes."""
import ctypes
import os

here = os.path.dirname(os.path.abspath(__file__))
lib_path = os.path.abspath(os.path.join(here, "..", "..", "..", "build", "libabi.so"))
abi = ctypes.CDLL(lib_path)


class abi_hash_table(ctypes.Structure):
    pass  # opaque handle


HT_VISIT = ctypes.CFUNCTYPE(None, ctypes.c_char_p, ctypes.c_int64, ctypes.c_void_p)

abi.ht_new.restype = ctypes.POINTER(abi_hash_table)
abi.ht_free.argtypes = [ctypes.POINTER(abi_hash_table)]
abi.ht_free.restype = None
abi.ht_set.argtypes = [ctypes.POINTER(abi_hash_table), ctypes.c_char_p, ctypes.c_int64]
abi.ht_set.restype = None
abi.ht_get.argtypes = [ctypes.POINTER(abi_hash_table), ctypes.c_char_p]
abi.ht_get.restype = ctypes.c_int64
abi.ht_has.argtypes = [ctypes.POINTER(abi_hash_table), ctypes.c_char_p]
abi.ht_has.restype = ctypes.c_int
abi.ht_del.argtypes = [ctypes.POINTER(abi_hash_table), ctypes.c_char_p]
abi.ht_del.restype = None
abi.ht_len.argtypes = [ctypes.POINTER(abi_hash_table)]
abi.ht_len.restype = ctypes.c_int
abi.ht_each.argtypes = [ctypes.POINTER(abi_hash_table), HT_VISIT, ctypes.c_void_p]
abi.ht_each.restype = None

ht = abi.ht_new()

abi.ht_set(ht, b"one", 1)
abi.ht_set(ht, b"two", 2)
abi.ht_set(ht, b"three", 3)
print(f"len={abi.ht_len(ht)}")

print(f"get(two)={abi.ht_get(ht, b'two')}")
print(f"has(four)={abi.ht_has(ht, b'four')}")

abi.ht_set(ht, b"two", 22)
print(f"get(two)={abi.ht_get(ht, b'two')}")

abi.ht_del(ht, b"one")
print(f"len={abi.ht_len(ht)}")
print(f"has(one)={abi.ht_has(ht, b'one')}")

print("each:")


def visit(key, value, userdata):
    print(f"{key.decode()}={value}")


cb = HT_VISIT(visit)
abi.ht_each(ht, cb, None)

abi.ht_free(ht)
