#include "./client.h"

static int client_alloc_recv_buf(Client *client, size_t recvBufSize)
{
    if (client == NULL) {
        fprintf(stderr, "args:client is NULL\n");
        return -1;
    }

    if ((client->recvBuf = (char *)malloc(sizeof(char) * recvBufSize)) == NULL) {
        perror("malloc(3)");
        return -1;
    }

    client->recvBufSize = recvBufSize;

    return 0;
}

Client *create_client(size_t recvBufSize)
{
    Client *client;

    client = (Client *)malloc(sizeof(Client));
    if (client == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    if (client_alloc_recv_buf(client, recvBufSize) < 0) {
        fprintf(stderr, "client_alloc_recv_buf() failed\n");
        return NULL;
    }

    if ((client->addr = alloc_sockaddr_in()) == NULL) {
        fprintf(stderr, "alloc_sockaddr_in() failed\n");
        return NULL;
    }

    client->nreceived = 0;

    return client;
}

int client_recv_message(Client *client)
{
    if (client == NULL) {
        fprintf(stderr, "args:client is NULL\n");
        return 99;
    }

    if ((client->nreceived = recv(client->sock, client->recvBuf, client->recvBufSize, 0)) < 0) {
        perror("recv(2)");
        return 6;
    }

    return 0;
}

int client_send_message(Client *client, char *message, size_t messageSize)
{
    if (client == NULL) {
        fprintf(stderr, "args:client is NULL\n");
        return 99;
    }

    if (send(client->sock, message, messageSize, 0) != messageSize) {
        perror("send(2)");
        return 7;
    }

    return 0;
}
