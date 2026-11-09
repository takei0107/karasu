#ifndef CLIENT_H
#define CLIENT_H

#include "./karasu.h"
#include "./net.h"

struct client_t {
    struct sockaddr_in *addr;
    int sock;
    char *recvBuf;
    size_t recvBufSize;
    ssize_t nreceived;
};
typedef struct client_t Client;

Client *create_client(size_t recvBufSize);
int client_recv_message(Client *client);
int client_send_message(Client *client, char *message, size_t messageSize);

#endif
