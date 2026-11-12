#include "./http_request.h"

static const int http_uri_max_len = HTTP_URI_LEN - 1;
static const int http_version_max_len = HTTP_VERSION_LEN - 1;

static bool check_method_length(size_t len)
{
    return (len + 1) <= HTTP_METHOD_LEN;
}

static int parse_method(char *str, struct request_line_t *request_line, char **nextp)
{
    char *p;

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    if (strstr(str, "GET ") == str
            || strstr(str, "POST ") == str
            || strstr(str, "PUT ") == str
            || strstr(str, "DELETE ") == str
            || strstr(str, "HEAD ") == str) {
        p = strchr(str, ' ');

        if (!check_method_length(p-str)) {
            fprintf(stderr, "invalid method length\n");
            return HTTP_STATUS_400_BAD_REQUEST;
        }

        strncpy(request_line->method, str, p-str);
        *nextp = p + 1;
    } else {
        fprintf(stderr, "invalid method\n");
        return HTTP_STATUS_405_METHOD_NOT_ALLOWED;
    }

    return 0;
}

static bool check_uri_length(size_t len)
{
    return len <= http_uri_max_len;
}

static int parse_uri(char *str, struct request_line_t *request_line, char **nextp)
{
    char *p;

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    if ((p = strchr(str, ' ')) == NULL) {
        fprintf(stderr, "invalid URI\n");
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    if (!check_uri_length(p-str)) {
        fprintf(stderr, "length of URI should be less than %d\n", http_uri_max_len);
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    strncpy(request_line->uri, str, p-str);
    *nextp = p + 1;

    return 0;
}

static bool check_version_length(size_t len)
{
    return len <= http_version_max_len;
}

static int parse_http_version(char *str, struct request_line_t *request_line)
{
    char *p;

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    if ((p = strstr(str, "HTTP/")) == str) {
        p += strlen("HTTP/");

        if (!check_version_length(strlen(p))) {
            fprintf(stderr, "length of HTTP-Version should be less than %d\n", http_version_max_len);
            return HTTP_STATUS_400_BAD_REQUEST;
        }

        strcpy(request_line->http_version, p);
    } else {
        fprintf(stderr, "invalid HTTP-Version\n");
        return HTTP_STATUS_400_BAD_REQUEST;
    }

    return 0;
}

static int parse_request_line(char *str, struct request_line_t *request_line)
{
    int result;
    char *nextp;

    if (request_line == NULL) {
        fprintf(stderr, "args:request_line is NULL\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    nextp = str;
    if ((result = parse_method(nextp, request_line, &nextp)) != 0) {
        fprintf(stderr, "parse_method() failed\n");
        return result;
    }

    if ((result = parse_uri(nextp, request_line, &nextp)) != 0) {
        fprintf(stderr, "parse_uri() failed\n");
        return result;
    }

    if ((result = parse_http_version(nextp, request_line)) != 0) {
        fprintf(stderr, "parse_http_version() failed\n");
        return result;
    }

    return 0;
}

HttpRequest *create_http_request()
{
    HttpRequest *req;

    req = (HttpRequest *)malloc(sizeof(HttpRequest));
    if (req == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    return req;
}

int http_request_read_request(HttpRequest *req, FILE *stream)
{
    char buf[HTTP_REQUEST_PARSER_BUFFER_SIZE];
    int result;

    if (req == NULL) {
        fprintf(stderr, "args:req is NULL\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    if (stream == NULL) {
        fprintf(stderr, "args:stream is NULL\n");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    if (fgets(buf, HTTP_REQUEST_PARSER_BUFFER_SIZE, stream) == NULL) {
        perror("fgets(3)");
        return HTTP_STATUS_500_INTERNAL_SERVER_ERROR;
    }

    buf[strcspn(buf, "\r\n")] = '\0';

    if (KARASU_IS_NG(result = parse_request_line(buf, &req->request_line))) {
        fprintf(stderr, "parse_request_line() failed\n");
        return result;
    }

    return 0;
}
