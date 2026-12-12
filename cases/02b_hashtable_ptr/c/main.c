/* Case 02b consumer: pointer-valued hash table with a destroy callback. */
#include <stdio.h>
#include <stdlib.h>

#include "abi.h"

static int freed = 0;

static void destroy(void* value) {
    freed++;
    free(value);
}

static void visit(const char* key, void* value, void* userdata) {
    (void)userdata;
    printf("%s=%d\n", key, *(int*)value);
}

int main(void) {
    abi_ptr_table* pt = htp_new();

    int* a = malloc(sizeof(int)); *a = 42;
    int* b = malloc(sizeof(int)); *b = 99;
    int* c = malloc(sizeof(int)); *c = 7;

    htp_set(pt, "alpha", a);
    htp_set(pt, "beta", b);
    htp_set(pt, "gamma", c);
    printf("len=%d\n", htp_len(pt));

    printf("get(beta)=%d\n", *(int*)htp_get(pt, "beta"));
    printf("has(delta)=%d\n", htp_has(pt, "delta"));

    htp_del(pt, "gamma");
    free(c);  /* ownership returned to the caller */
    printf("len=%d\n", htp_len(pt));

    printf("each:\n");
    htp_each(pt, visit, NULL);

    htp_free_full(pt, destroy);  /* frees alpha + beta */
    printf("freed=%d\n", freed);

    return 0;
}
