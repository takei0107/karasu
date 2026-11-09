#include "./client.h"

Client *create_client()
{
    Client *client;

    client = (Client *)malloc(sizeof(Client));
    if (client == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    if ((client->addr = alloc_sockaddr_in()) == NULL) {
        fprintf(stderr, "alloc_sockaddr_in() failed\n");
        return NULL;
    }

    return client;
}
