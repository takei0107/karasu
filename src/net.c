#include "./net.h"

struct sockaddr_in *alloc_sockaddr_in()
{
    struct sockaddr_in *addr;

    if ((addr = (struct sockaddr_in *)malloc(sizeof(struct sockaddr_in))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    return addr;
}
