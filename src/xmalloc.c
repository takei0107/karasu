#include "xmalloc.h"

XmallocResult xmalloc(size_t size)
{
    void *ptr;

    if ((ptr = malloc(size)) == NULL) {
        return (XmallocResult) {
            .internal = ERROR(ErrorMallocFailed),
            .ptr = NULL,
        };
    }

    return (XmallocResult) {
        .internal = SUCCESS(),
        .ptr = ptr,
    };
}
