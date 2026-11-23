#include "./http_request_reader.h"

HttpRequestReader *create_http_request_reader(HttpContext *ctx, size_t reader_buffer_size)
{
    HttpRequestReader *reader;

    if (ctx == NULL) {
        fprintf(stderr, "args:ctx is NULL\n");
        return NULL;
    }

    if (!ctx->is_initialized) {
        fprintf(stderr, "context is not initialized\n");
        return NULL;
    }

    if ((reader = (HttpRequestReader *)malloc(sizeof(HttpRequestReader))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    if ((reader->stream_reader = create_stream_reader(ctx->request_stream, reader_buffer_size)) == NULL) {
        fprintf(stderr, "create_stream_reader() failed\n");
        return NULL;
    }

    return reader;
}

void free_http_request_reader(HttpRequestReader *reader)
{
    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return;
    }

    free_stream_reader(reader->stream_reader);
    free(reader);

    return;
}

bool http_request_reader_reached_eof(HttpRequestReader *reader)
{
    return stream_reader_reached_eof(reader->stream_reader);
}

String *http_request_reader_read_line(HttpRequestReader *reader, HttpContext *ctx, bool exclude_line_break)
{
    String *line;

    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if (ctx == NULL) {
        fprintf(stderr, "args:ctx is NULL\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if ((line = stream_reader_read_line(reader->stream_reader, exclude_line_break)) == NULL) {
        if (!http_request_reader_reached_eof(reader)) {
            fprintf(stderr, "stream_reader_read_line failed\n");
            http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        }
        return NULL;
    }

    return line;
}
