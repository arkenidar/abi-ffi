/*
 * abi.h — canonical C header declaring the ABI exposed by nimlib.
 *
 * This header is the single source of truth for C/C++ consumers. Every
 * declaration here must match a corresponding `{.exportc, cdecl.}` proc in
 * nimlib/src/abi.nim.
 */

#ifndef ABI_H
#define ABI_H

#define ABI_VERSION 1

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

int abi_version(void);

/* ---- primitives ---- */
int    abi_add(int a, int b);
int    abi_sub(int a, int b);
double abi_mul(double a, double b);
int    abi_is_even(int a);                /* 1 if even, 0 otherwise */

/* ---- Point struct ---- */
typedef struct Point {
    int x;
    int y;
} Point;

Point   abi_point_new(int x, int y);      /* returned by value */
Point*  abi_point_heap_new(int x, int y); /* heap; free with abi_free */
void    abi_point_move(Point* p, int dx, int dy);
double  abi_point_len(const Point* p);
int     abi_point_dot(const Point* a, const Point* b);

/* ---- raw arrays / pointers ---- */
int*   abi_int_array_new(int n);          /* heap; free with abi_free */
void   abi_int_array_fill(int* arr, int n, int v);
int    abi_int_array_sum(const int* arr, int n);

/* ---- memory ownership ---- */
void   abi_free(void* p);

/* ---- hash table (opaque handle) ---- */
typedef struct abi_hash_table abi_hash_table;

abi_hash_table* ht_new(void);
void   ht_free(abi_hash_table* ht);
void   ht_set(abi_hash_table* ht, const char* key, int64_t value);
int64_t ht_get(abi_hash_table* ht, const char* key);
int    ht_has(abi_hash_table* ht, const char* key);          /* 1/0 */
void   ht_del(abi_hash_table* ht, const char* key);
int    ht_len(abi_hash_table* ht);

typedef void (*ht_visit_fn)(const char* key, int64_t value, void* userdata);
void   ht_each(abi_hash_table* ht, ht_visit_fn fn, void* userdata);

/* ---- hash table: pointer values (versatile) ---- */
typedef struct abi_ptr_table abi_ptr_table;
typedef void (*ht_destroy_fn)(void* value);

abi_ptr_table* htp_new(void);
void   htp_free(abi_ptr_table* pt);                             /* table only, NOT values */
void   htp_free_full(abi_ptr_table* pt, ht_destroy_fn destroy); /* destroys remaining values */
void   htp_set(abi_ptr_table* pt, const char* key, void* value);
void*  htp_get(abi_ptr_table* pt, const char* key);             /* NULL if absent */
int    htp_has(abi_ptr_table* pt, const char* key);
void   htp_del(abi_ptr_table* pt, const char* key);             /* value ownership → caller */
int    htp_len(abi_ptr_table* pt);

typedef void (*htp_visit_fn)(const char* key, void* value, void* userdata);
void   htp_each(abi_ptr_table* pt, htp_visit_fn fn, void* userdata);

#ifdef __cplusplus
}
#endif

#endif /* ABI_H */
