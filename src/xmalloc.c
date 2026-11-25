#include "xmalloc.h"

PtrResult xmalloc(size_t size)
{
    void *ptr;

    if ((ptr = malloc(size)) == NULL) {
        return ERROR_PTR_RESULT(ERROR(ERROR_MALLOC_FAILED));
    }

    return SUCCESS_PTR_RESULT(ptr);
}
