-- Case 02 consumer: exercise the opaque hash-table handle via LuaJIT FFI.
local ffi = require("ffi")

ffi.cdef[[
typedef struct abi_hash_table abi_hash_table;

abi_hash_table* ht_new(void);
void  ht_free(abi_hash_table* ht);
void  ht_set(abi_hash_table* ht, const char* key, int64_t value);
int64_t ht_get(abi_hash_table* ht, const char* key);
int   ht_has(abi_hash_table* ht, const char* key);
void  ht_del(abi_hash_table* ht, const char* key);
int   ht_len(abi_hash_table* ht);

typedef void (*ht_visit_fn)(const char* key, int64_t value, void* userdata);
void  ht_each(abi_hash_table* ht, ht_visit_fn fn, void* userdata);
]]

local abi = ffi.load("abi")

local ht = abi.ht_new()

abi.ht_set(ht, "one", 1)
abi.ht_set(ht, "two", 2)
abi.ht_set(ht, "three", 3)
print("len=" .. tostring(abi.ht_len(ht)))

print("get(two)=" .. tonumber(abi.ht_get(ht, "two")))
print("has(four)=" .. tostring(abi.ht_has(ht, "four")))

abi.ht_set(ht, "two", 22)
print("get(two)=" .. tonumber(abi.ht_get(ht, "two")))

abi.ht_del(ht, "one")
print("len=" .. tostring(abi.ht_len(ht)))
print("has(one)=" .. tostring(abi.ht_has(ht, "one")))

print("each:")
local visit = ffi.cast("ht_visit_fn", function(key, value, userdata)
    print(ffi.string(key) .. "=" .. tonumber(value))
end)
abi.ht_each(ht, visit, nil)

abi.ht_free(ht)
