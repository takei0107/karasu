#ifndef HTTP_REQUEST_H
#define HTTP_REQUEST_H

#include "./karasu.h"

#include "./string_ext.h"

#include "./http.h"
#include "./http_request_reader.h"
#include "./http_context.h"

#define HTTP_REQUEST_READER_BUFFER_SIZE 2048

struct request_line_t {
    String *method;
    String *uri;
    String *http_version;
};

struct http_request_t {
    struct request_line_t *request_line;
};
typedef struct http_request_t HttpRequest;

HttpRequest *read_http_request(const HttpConfig *restrict conf, HttpContext *ctx);

#endif
