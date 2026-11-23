#include "./http_config.h"

HttpConfig *create_http_config()
{
    HttpConfig *conf;

    if ((conf = (HttpConfig*)malloc(sizeof(HttpConfig))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    return conf;
}
