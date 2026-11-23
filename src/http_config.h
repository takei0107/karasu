#ifndef HTTP_CONFIG_H
#define HTTP_CONFIG_H

#include "./http.h"

struct http_config_t {
    size_t request_reader_buffer_size;
};
typedef struct http_config_t HttpConfig;

HttpConfig *create_http_config();

#endif
