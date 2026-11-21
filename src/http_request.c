#include "./http_request.h"

static bool is_valid_method(const String *method)
{
    return (string_compare_str(method, "GET") == 0)
        || (string_compare_str(method, "POST") == 0)
        || (string_compare_str(method, "PUT") == 0)
        || (string_compare_str(method, "DELETE") == 0)
        || (string_compare_str(method, "HEAD") == 0);
}

static int parse_method(StringTokenizer *tok, struct request_line_t *request_line)
{
    if (tok == NULL) {
        fprintf(stderr, "args:tok is NULL\n");
        return NG;
    }

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return NG;
    }

    if (!string_tokenizer_has_next(tok)) {
        fprintf(stderr, "invalid token\n");
        return NG;
    }

    if ((request_line->method = string_tokenizer_next(tok)) == NULL) {
        fprintf(stderr, "string_tokenizer_next() failed\n");
        return NG;
    }

    if (!is_valid_method(request_line->method)) {
        fprintf(stderr, "invalid method\n");
        return NG;
    }

    return OK;
}

static int parse_uri(StringTokenizer *tok, struct request_line_t *request_line)
{
    if (tok == NULL) {
        fprintf(stderr, "args:tok is NULL\n");
        return -1;
    }

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return -1;
    }

    if (!string_tokenizer_has_next(tok)) {
        fprintf(stderr, "invalid token\n");
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    if ((request_line->uri = string_tokenizer_next(tok)) == NULL) {
        fprintf(stderr, "string_tokenizer_next() failed\n");
        return -1;
    }

    return 0;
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

static int pick_http_version(const String *full_http_version, struct request_line_t *request_line)
{
    char *p;

    if (full_http_version == NULL) {
        fprintf(stderr, "args:full_http_version is NULL\n");
        return -1;
    }

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return -1;
    }

    if (string_strstr_str(full_http_version, HTTP_VERSION_PREFIX) != string_to_str(full_http_version)) {
        fprintf(stderr, "invalid HTTP-version\n");
        return -1;
    }

    p = string_to_str(full_http_version) + strlen(HTTP_VERSION_PREFIX);

    if ((request_line->http_version = create_string_from_buf(p, HTTP_VERSION_STRING_LEN)) == NULL) {
        fprintf(stderr, "create_string_from_buf() failed\n");
        return -1;
    }

    return 0;
}

static int parse_http_version(StringTokenizer *tok, struct request_line_t *request_line)
{
    String *full_http_version;

    if (tok == NULL) {
        fprintf(stderr, "args:tok is NULL\n");
        return -1;
    }

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return -1;
    }

    if (!string_tokenizer_has_next(tok)) {
        fprintf(stderr, "invalid token\n");
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    if ((full_http_version = string_tokenizer_next(tok)) == NULL) {
        fprintf(stderr, "string_tokenizer_next() failed\n");
        return -1;
    }

    if (pick_http_version(full_http_version, request_line) != 0) {
        fprintf(stderr, "pick_http_version() failed\n");
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    if (!is_valid_http_version(request_line->http_version)) {
        fprintf(stderr, "invalid HTTP-version\n");
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    return 0;
}

static int parse_request_line(const String *line, struct request_line_t *request_line)
{
    StringTokenizer *tok;
    int result;

    if (line == NULL) {
        fprintf(stderr, "args:line is NULL\n");
        return -1;
    }

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return -1;
    }

    if ((tok = create_string_tokenizer(line, SPACE)) == NULL) {
        fprintf(stderr, "create_string_tokenizer() failed\n");
        return -1;
    }

    if ((result = parse_method(tok, request_line)) != 0) {
        fprintf(stderr, "parse_method() failed\n");
        return result;
    }

    if ((result = parse_uri(tok, request_line)) != 0) {
        fprintf(stderr, "parse_uri() failed\n");
        return result;
    }

    if ((result = parse_http_version(tok, request_line)) != 0) {
        fprintf(stderr, "parse_http_version() failed\n");
        return result;
    }

    if (string_tokenizer_has_next(tok)) {
        fprintf(stderr, "unexpected token\n");
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    return 0;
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

HttpRequest *create_http_request()
{
    HttpRequest *req;

    req = (HttpRequest *)malloc(sizeof(HttpRequest));
    if (req == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    if ((req->request_line = create_request_line_t()) == NULL) {
        fprintf(stderr, "create_request_line() failed\n");
        return NULL;
    }

    return req;
}

int http_request_read_request(HttpRequest *req, HttpProcessor *proc)
{
    char buf[HTTP_REQUEST_PARSER_BUFFER_SIZE];
    int result;
    ssize_t lineLen;
    String *line;
    bool next_is_lf;

    if (req == NULL) {
        http_processor_set_status_code(proc, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        fprintf(stderr, "args:req is NULL\n");
        return KARASU_NG;
    }

    if (stream == NULL) {
        http_processor_set_status_code(proc, HTTP_STATUS_500_INTERNAL_SERVER_ERROR);
        fprintf(stderr, "args:stream is NULL\n");
        return KARASU_NG;
    }

    if ((lineLen = get_line_excluded_lf(stream, buf, sizeof(buf)/sizeof(buf[0]), &next_is_lf)) < 0) {
        fprintf(stderr, "get_line_excluded_lf() failed\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    if ((line = create_string_from_buf(buf, (size_t)lineLen)) == NULL) {
        fprintf(stderr, "create_string_from_buf() failed\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    if ((result = parse_request_line(line, &req->request_line)) != 0) {
        fprintf(stderr, "parse_request_line() failed\n");
        return result;
    }

    return 0;
}
