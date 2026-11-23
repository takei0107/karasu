#include "http_request.h"

static HttpRequest *create_http_request();
static struct request_line_t *create_request_line_t();
static struct request_line_t *read_request_line(HttpRequestReader *reader, HttpContext *ctx);

static bool is_valid_method(const String *method)
{
    return (string_compare_str(method, "GET") == 0)
        || (string_compare_str(method, "POST") == 0)
        || (string_compare_str(method, "PUT") == 0)
        || (string_compare_str(method, "DELETE") == 0)
        || (string_compare_str(method, "HEAD") == 0);
}

static karasu_result_int parse_method(StringTokenizer *tok, struct request_line_t *request_line, HttpContext *ctx)
{
    if (!string_tokenizer_has_next(tok)) {
        fprintf(stderr, "invalid token\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    if ((request_line->method = string_tokenizer_next(tok)) == NULL) {
        fprintf(stderr, "string_tokenizer_next() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return KARASU_NG;
    }

    if (!is_valid_method(request_line->method)) {
        fprintf(stderr, "invalid method\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    return KARASU_OK;
}

static karasu_result_int parse_uri(StringTokenizer *tok, struct request_line_t *request_line, HttpContext *ctx)
{
    if (!string_tokenizer_has_next(tok)) {
        fprintf(stderr, "invalid token\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    if ((request_line->uri = string_tokenizer_next(tok)) == NULL) {
        fprintf(stderr, "string_tokenizer_next() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return KARASU_NG;
    }

    return KARASU_OK;
}

static bool is_valid_http_version(const String *http_version)
{
    char *version;
    int i, n;

    n = sizeof(valid_http_versions) / sizeof(valid_http_versions[0]);
    for (i = 0, version = valid_http_versions[i]; i < n; i++, version = valid_http_versions[i]) {
        if (string_compare_str(http_version, version) == 0) {
            return true;
        }
    }

    return false;
}

static karasu_result_int pick_http_version(const String *full_http_version, struct request_line_t *request_line, HttpContext *ctx)
{
    char *p;

    if (string_strstr_str(full_http_version, HTTP_VERSION_PREFIX) != string_to_str(full_http_version)) {
        fprintf(stderr, "invalid HTTP-Version\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    p = string_to_str(full_http_version) + HTTP_VERSION_PREFIX_LEN;

    if (*(p + 3) != '\0') {
        fprintf(stderr, "invalid HTTP-Version decimal\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    if ((request_line->http_version = create_string_from_buf(p, HTTP_VERSION_STRING_LEN)) == NULL) {
        fprintf(stderr, "create_string_from_buf() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return KARASU_NG;
    }

    return KARASU_OK;
}

static karasu_result_int parse_http_version(StringTokenizer *tok, struct request_line_t *request_line, HttpContext *ctx)
{
    String *full_http_version;

    if (!string_tokenizer_has_next(tok)) {
        fprintf(stderr, "invalid token\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    if ((full_http_version = string_tokenizer_next(tok)) == NULL) {
        fprintf(stderr, "string_tokenizer_next() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return KARASU_NG;
    }

    if (pick_http_version(full_http_version, request_line, ctx) != KARASU_OK) {
        fprintf(stderr, "pick_http_version() failed\n");
        return KARASU_NG;
    }

    if (!is_valid_http_version(request_line->http_version)) {
        fprintf(stderr, "invalid HTTP-version\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    return KARASU_OK;
}

static karasu_result_int parse_request_line(const String *line, struct request_line_t *request_line, HttpContext *ctx)
{
    StringTokenizer *tok;

    if ((tok = create_string_tokenizer(line, SPACE)) == NULL) {
        fprintf(stderr, "create_string_tokenizer() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return KARASU_NG;
    }

    if (parse_method(tok, request_line, ctx) != KARASU_OK) {
        fprintf(stderr, "parse_method() failed\n");
        return KARASU_NG;
    }

    if (parse_uri(tok, request_line, ctx) != KARASU_OK) {
        fprintf(stderr, "parse_uri() failed\n");
        return KARASU_NG;
    }

    if (parse_http_version(tok, request_line, ctx) != KARASU_OK) {
        fprintf(stderr, "parse_http_version() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    if (string_tokenizer_has_next(tok)) {
        fprintf(stderr, "unexpected token\n");
        http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        return KARASU_NG;
    }

    free_string_tokenizer(tok);

    return KARASU_OK;
}

static struct request_line_t *read_request_line(HttpRequestReader *reader, HttpContext *ctx)
{
    struct request_line_t *request_line;
    String *line;

    if ((request_line = create_request_line_t()) == NULL) {
        fprintf(stderr, "create_request_line_t() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if ((line = http_request_reader_read_line(reader, ctx)) == NULL) {
        if (http_request_reader_reached_eof(reader)) {
            fprintf(stderr, "unexpected EOF\n");
            http_context_set_status_code(ctx, HTTP_STATUS_400_BAD_REQUEST);
        } else {
            fprintf(stderr, "http_request_reader_read_line() failed\n");
            http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        }
        return NULL;
    }

    if (parse_request_line(line, request_line, ctx) != KARASU_OK) {
        fprintf(stderr, "parse_request_line() failed\n");
        return NULL;
    }

    free_string(line);

    return request_line;
}

static struct request_line_t *create_request_line_t()
{
    struct request_line_t *l;

    if ((l = (struct request_line_t *)malloc(sizeof(struct request_line_t))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    return l;
}

static HttpRequest *create_http_request()
{
    HttpRequest *req;

    req = (HttpRequest *)malloc(sizeof(HttpRequest));
    if (req == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    return req;
}

HttpRequest *read_http_request(const HttpConfig *restrict conf, HttpContext *ctx)
{
    HttpRequest *req;
    HttpRequestReader *reader;

    if (conf == NULL) {
        fprintf(stderr, "args:conf is NULL\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if (ctx == NULL) {
        fprintf(stderr, "args:ctx is NULL\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if (!ctx->is_initialized) {
        fprintf(stderr, "http-context is not initialized\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if ((req = create_http_request()) == NULL) {
        fprintf(stderr, "create_http_request() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if ((reader = create_http_request_reader(conf, ctx)) == NULL) {
        fprintf(stderr, "create_http_request_reader() failed\n");
        http_context_set_status_code(ctx, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        return NULL;
    }

    if ((req->request_line = read_request_line(reader, ctx)) == NULL) {
        fprintf(stderr, "read_request_line() failed\n");
        return NULL;
    }

    free_http_request_reader(reader);

    return req;
}
