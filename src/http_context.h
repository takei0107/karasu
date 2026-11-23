#ifndef HTTP_PROCESSOR_H
#define HTTP_PROCESSOR_H

// must not include http_request_*.h
#include "./http.h"

struct http_context_t {
    FILE *request_stream;
    size_t request_reader_buffer_size;
    int status_code;
    bool is_initialized;
};
typedef struct http_context_t HttpContext;

struct http_context_init_param {
    FILE *request_stream;
};
typedef struct http_context_init_param HttpContextInitParam;

HttpContext *create_http_context();
karasu_result_int http_context_init(HttpContext *ctx, HttpContextInitParam *param);

void http_context_set_status_code(HttpContext *ctx, int status_code);
int http_context_status_code(HttpContext *ctx);

#endif
