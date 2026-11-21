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

karasu_result_int http_request_reader_read_line(HttpRequestReader *reader, HttpContext *ctx)
{
    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return KARASU_NG;
    }

    if (ctx == NULL) {
        fprintf(stderr, "args:ctx is NULL\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return KARASU_NG;
    }

    return KARASU_OK;
}
