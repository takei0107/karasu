#ifndef CLIENT_H
#define CLIENT_H

#include "./karasu.h"
#include "./net.h"

struct client_t {
    struct sockaddr_in *addr;
    int sock;
};
typedef struct client_t Client;

Client *create_client();

#endif
