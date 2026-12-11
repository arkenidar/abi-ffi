/* Case 02 consumer: exercise the opaque hash-table handle from C. */
#include <stdio.h>

#include "abi.h"

static void visit(const char* key, int64_t value, void* userdata) {
    (void)userdata;
    printf("%s=%lld\n", key, (long long)value);
}

int main(void) {
    abi_hash_table* ht = ht_new();

    ht_set(ht, "one", 1);
    ht_set(ht, "two", 2);
    ht_set(ht, "three", 3);
    printf("len=%d\n", ht_len(ht));

    printf("get(two)=%lld\n", (long long)ht_get(ht, "two"));
    printf("has(four)=%d\n", ht_has(ht, "four"));

    ht_set(ht, "two", 22);
    printf("get(two)=%lld\n", (long long)ht_get(ht, "two"));

    ht_del(ht, "one");
    printf("len=%d\n", ht_len(ht));
    printf("has(one)=%d\n", ht_has(ht, "one"));

    printf("each:\n");
    ht_each(ht, visit, NULL);

    ht_free(ht);
    return 0;
}
