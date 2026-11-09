#ifndef SERVER_H
#define SERVER_H

#include "./karasu.h"
#include "./net.h"
#include "./client.h"

struct server_t {
    struct sockaddr_in *addr;
    int sock;
    unsigned short port;
};
typedef struct server_t Server;

Server *create_server();
int server_run(Server *server, unsigned short port, int backlog);
int server_wait_until_accepted(Server *server, Client *client);

#endif
