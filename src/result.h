#ifndef ERROR_H
#define ERROR_H

#include "karasu.h"

enum error_reason {
    NONE,
    COMMON_ERROR,
    ERROR_MALLOC_FAILED,
};
typedef enum error_reason ErrorReason;

struct result_t {
    ErrorReason reason;
    int system_errno;
    const char *file;
    int line;
};
typedef struct result_t Result;

#define ERROR(r) \
    ((Result) { \
        .reason = r, \
        .system_errno = errno, \
        .file = __FILE__, \
        .line = __LINE__ \
    })

#define COMMON_ERROR() \
    ((Result) { \
        .reason = COMMON_ERROR, \
        .system_errno = 0, \
        .file = __FILE__, \
        .line = __LINE__ \
     })

#define SUCCESS() \
    ((Result) { \
        .reason = NONE, \
        .system_errno = 0, \
        .file = NULL, \
        .line = 0 \
    })

#define RESULT_IS_SUCCESS(r) \
    ((r.reason == NONE) ? true : false)

struct ptr_result_t {
    Result inner;
    void *ptr;
};
typedef struct ptr_result_t PtrResult;

#define ERROR_PTR_RESULT(r) \
    ((PtrResult) { \
        .inner = r, \
        .ptr = NULL \
     })

#define SUCCESS_PTR_RESULT(p) \
    ((PtrResult) { \
        .inner = SUCCESS(), \
        .ptr = p \
     })

#endif
