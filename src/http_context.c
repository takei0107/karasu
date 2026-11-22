#include "./http_context.h"

HttpContext *create_http_context()
{
    HttpContext *ctx;

    if ((ctx = (HttpContext *)malloc(sizeof(HttpContext))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    ctx->is_initialized = false;

    return ctx;
}

karasu_result_int http_context_init(HttpContext *ctx, HttpContextInitParam *param)
{
    if (ctx == NULL) {
        fprintf(stderr, "args:param is NULL\n");
        return KARASU_NG;
    }

    if (param == NULL) {
        fprintf(stderr, "args:param is NULL\n");
        return KARASU_NG;
    }

    ctx->is_initialized = true;
    ctx->request_stream = param->request_stream;
    ctx->status_code = 0;

    return KARASU_OK;
}

void http_context_set_status_code(HttpContext *ctx, int status_code)
{
    ctx->status_code = status_code;
}

int http_context_status_code(HttpContext *ctx)
{
    return ctx->status_code;
}
