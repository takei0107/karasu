#ifndef HTTP_REQUEST_READER_H
#define HTTP_REQUEST_READER_H

#include "./stream_reader.h"

#include "./http.h"
#include "./http_context.h"

struct http_request_reader_t {
    StreamReader *stream_reader;
};
typedef struct http_request_reader_t HttpRequestReader;

HttpRequestReader *create_http_request_reader(HttpContext *ctx, size_t reader_buf_size);
void free_http_request_reader(HttpRequestReader *reader);

String *http_request_reader_read_line(HttpRequestReader *reader, HttpContext *ctx, bool exclude_line_break);

bool http_request_reader_reached_eof(HttpRequestReader *reader);

#endif
