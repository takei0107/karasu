#ifndef HTTP_REQUEST_READER_H
#define HTTP_REQUEST_READER_H

#include "./stream_reader.h"

#include "./http.h"
#include "./http_config.h"
#include "./http_context.h"

struct http_request_reader_t {
    StreamReader *stream_reader;
};
typedef struct http_request_reader_t HttpRequestReader;

HttpRequestReader *create_http_request_reader(const HttpConfig *restrict conf, HttpContext *ctx);
void free_http_request_reader(HttpRequestReader *reader);

String *http_request_reader_read_line(HttpRequestReader *reader, HttpContext *ctx);

bool http_request_reader_reached_eof(HttpRequestReader *reader);

#endif
