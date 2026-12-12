-- Case 02b consumer: pointer-valued hash table with a destroy callback.
local ffi = require("ffi")

ffi.cdef[[
void* malloc(size_t size);
void  free(void* p);

typedef struct abi_ptr_table abi_ptr_table;
typedef void (*ht_destroy_fn)(void* value);
typedef void (*htp_visit_fn)(const char* key, void* value, void* userdata);

abi_ptr_table* htp_new(void);
void  htp_free(abi_ptr_table* pt);
void  htp_free_full(abi_ptr_table* pt, ht_destroy_fn destroy);
void  htp_set(abi_ptr_table* pt, const char* key, void* value);
void* htp_get(abi_ptr_table* pt, const char* key);
int   htp_has(abi_ptr_table* pt, const char* key);
void  htp_del(abi_ptr_table* pt, const char* key);
int   htp_len(abi_ptr_table* pt);
void  htp_each(abi_ptr_table* pt, htp_visit_fn fn, void* userdata);
]]

local abi = ffi.load("abi")

local freed = 0

local function newint(n)
    local p = ffi.cast("int*", ffi.C.malloc(ffi.sizeof("int")))
    p[0] = n
    return p
end

local destroy = ffi.cast("ht_destroy_fn", function(value)
    freed = freed + 1
    ffi.C.free(value)
end)

local pt = abi.htp_new()

abi.htp_set(pt, "alpha", newint(42))
abi.htp_set(pt, "beta", newint(99))
abi.htp_set(pt, "gamma", newint(7))
print("len=" .. tostring(abi.htp_len(pt)))

print("get(beta)=" .. tostring(ffi.cast("int*", abi.htp_get(pt, "beta"))[0]))
print("has(delta)=" .. tostring(abi.htp_has(pt, "delta")))

local c = abi.htp_get(pt, "gamma")
abi.htp_del(pt, "gamma")
ffi.C.free(c)  -- ownership returned to the caller
print("len=" .. tostring(abi.htp_len(pt)))

print("each:")
local visit = ffi.cast("htp_visit_fn", function(key, value, userdata)
    print(ffi.string(key) .. "=" .. tostring(ffi.cast("int*", value)[0]))
end)
abi.htp_each(pt, visit, nil)

abi.htp_free_full(pt, destroy)  -- frees alpha + beta
print("freed=" .. tostring(freed))
