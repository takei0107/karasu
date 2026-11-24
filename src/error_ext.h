#ifndef ERROR_H
#define ERROR_H

#include "karasu.h"

enum error_reason {
    Success,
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

#define ERROR(error_reason) \
    ((Result) { \
        .reason = error_reason, \
        .system_errno = errno, \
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

#endif
