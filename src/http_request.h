#ifndef HTTP_REQUEST_H
#define HTTP_REQUEST_H

#include "./karasu.h"
#include "./http.h"

#define HTTP_METHOD_LEN 7
#define HTTP_URI_LEN 1024
#define HTTP_VERSION_LEN 4

#define HTTP_REQUEST_PARSER_BUFFER_SIZE 2048

struct request_line_t {
    char method[HTTP_METHOD_LEN]; // string
    char uri[HTTP_URI_LEN]; // string
    char http_version[HTTP_VERSION_LEN]; //string
};

struct http_request_t {
    struct request_line_t request_line;
};
typedef struct http_request_t HttpRequest;

HttpRequest *create_http_request();
int http_request_read_request(HttpRequest *req, FILE *stream);

#endif
