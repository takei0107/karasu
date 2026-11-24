#ifndef XMALLOC_H
#define XMALLOC_H

#include "karasu.h"
#include "error_ext.h"

struct xmalloc_result_t {
    Result internal;
    void *ptr;
};
typedef struct xmalloc_result_t XmallocResult;

XmallocResult xmalloc(size_t size);

#endif
