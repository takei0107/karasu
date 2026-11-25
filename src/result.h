#ifndef ERROR_H
#define ERROR_H

#include "karasu.h"

enum error_reason {
    Success,
    CommonError,
    ErrorMallocFailed,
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
        .reason = CommonError, \
        .system_errno = 0, \
        .file = __FILE__, \
        .line = __LINE__ \
     })

#define SUCCESS() \
    ((Result) { \
        .reason = Success, \
        .system_errno = 0, \
        .file = NULL, \
        .line = 0 \
    })

#define RESULT_IS_SUCCESS(r) \
    ((r.reason == Success) ? true : false)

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
