#include "xmalloc.h"

PtrResult xmalloc(size_t size)
{
    void *ptr;

    if ((ptr = malloc(size)) == NULL) {
        return ERROR_PTR_RESULT(ERROR(ErrorMallocFailed));
    }

    return SUCCESS_PTR_RESULT(ptr);
}
