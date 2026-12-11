-- Case 01 consumer: exercise the abi library via LuaJIT FFI.
local ffi = require("ffi")

ffi.cdef[[
int  abi_version(void);
int  abi_add(int a, int b);
int  abi_sub(int a, int b);
double abi_mul(double a, double b);
int  abi_is_even(int a);

typedef struct Point { int x; int y; } Point;

Point   abi_point_new(int x, int y);
Point*  abi_point_heap_new(int x, int y);
void    abi_point_move(Point* p, int dx, int dy);
double  abi_point_len(const Point* p);
int     abi_point_dot(const Point* a, const Point* b);

int*  abi_int_array_new(int n);
void  abi_int_array_fill(int* arr, int n, int v);
int   abi_int_array_sum(const int* arr, int n);

void  abi_free(void* p);
]]

local abi = ffi.load("abi")

print("version=" .. abi.abi_version())
print("add=" .. abi.abi_add(2, 3))
print("sub=" .. abi.abi_sub(7, 2))
print(string.format("mul=%.1f", abi.abi_mul(2.5, 4.0)))
print("is_even(4)=" .. abi.abi_is_even(4))
print("is_even(5)=" .. abi.abi_is_even(5))

local p = abi.abi_point_new(3, 4)
print(string.format("point=(%d,%d)", p.x, p.y))
print(string.format("point_len=%.1f", abi.abi_point_len(p)))
abi.abi_point_move(p, 1, 2)
print(string.format("moved=(%d,%d)", p.x, p.y))

local q = abi.abi_point_heap_new(5, 6)
print(string.format("heap_point=(%d,%d)", q.x, q.y))
print("dot=" .. abi.abi_point_dot(p, q))
abi.abi_free(q)

local arr = abi.abi_int_array_new(4)
abi.abi_int_array_fill(arr, 4, 7)
print("array_sum=" .. abi.abi_int_array_sum(arr, 4))
abi.abi_free(arr)
