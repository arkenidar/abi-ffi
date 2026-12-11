/* Case 01 consumer: exercise the abi library from plain C. */
#include <stdio.h>

#include "abi.h"

int main(void) {
    printf("version=%d\n", abi_version());
    printf("add=%d\n", abi_add(2, 3));
    printf("sub=%d\n", abi_sub(7, 2));
    printf("mul=%.1f\n", abi_mul(2.5, 4.0));
    printf("is_even(4)=%d\n", abi_is_even(4));
    printf("is_even(5)=%d\n", abi_is_even(5));

    Point p = abi_point_new(3, 4);
    printf("point=(%d,%d)\n", p.x, p.y);
    printf("point_len=%.1f\n", abi_point_len(&p));
    abi_point_move(&p, 1, 2);
    printf("moved=(%d,%d)\n", p.x, p.y);

    Point* q = abi_point_heap_new(5, 6);
    printf("heap_point=(%d,%d)\n", q->x, q->y);
    printf("dot=%d\n", abi_point_dot(&p, q));
    abi_free(q);

    int* arr = abi_int_array_new(4);
    abi_int_array_fill(arr, 4, 7);
    printf("array_sum=%d\n", abi_int_array_sum(arr, 4));
    abi_free(arr);

    return 0;
}
