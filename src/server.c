#include "./server.h"

static int make_server_socket()
{
    int sock;

    if ((sock = socket(AF_INET, SOCK_STREAM, 0)) < 0) {
        perror("socket(2)");
        return -1;
    }

    return sock;
}

static int prepare_server_address(struct sockaddr_in *addr, unsigned short port)
{
    if (addr == NULL) {
        fprintf(stderr, "args:addr is NULL\n");
        return 99;
    }

    memset(addr, 0, sizeof(*addr));
    addr->sin_family = AF_INET;
    addr->sin_addr.s_addr = htonl(INADDR_ANY);
    addr->sin_port = htons(port);

    return 0;
}

static int bind_socket(int sock, struct sockaddr_in *addr)
{
    if (addr == NULL) {
        fprintf(stderr, "args:addr is NULL\n");
        return 99;
    }

    if (bind(sock, (struct sockaddr *)addr, sizeof(*addr)) < 0) {
        perror("bind(2)");
        return 3;
    }

    return 0;
}

static int start_listening(int sock, int backlog)
{
    if (listen(sock, backlog) < 0) {
        perror("listen(2)");
        return 4;
    }

    return 0;
}

Server *create_server()
{
    Server *server;

    server = (Server *)malloc(sizeof(Server));
    if (server == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    if ((server->addr = alloc_sockaddr_in()) == NULL) {
        fprintf(stderr, "alloc_sockaddr_in() failed\n");
        return NULL;
    }

    return server;
}

int server_run(Server *server, unsigned short port, int backlog)
{
    int result;

    if (server == NULL) {
        fprintf(stderr, "args:server is NULL\n");
        return 99;
    }

    server->port = port;

    if ((server->sock = make_server_socket()) < 0) {
        fprintf(stderr, "make_server_socket() failed\n");
        return 2;
    }

    if ((result = prepare_server_address(server->addr, server->port)) != 0) {
        fprintf(stderr, "prepare_server_address() failed\n");
        return result;
    }

    if ((result = bind_socket(server->sock, server->addr)) != 0) {
        fprintf(stderr, "bind_socket() failed\n");
        return result;
    }

    if ((result = start_listening(server->sock, backlog)) != 0) {
        fprintf(stderr, "start_listening() failed\n");
        return result;
    }

    return 0;
}

int server_wait_until_accepted(Server *server, Client *client)
{
    socklen_t clientAddrLen;

    if (server == NULL) {
        fprintf(stderr, "args:server is NULL\n");
        return 99;
    }

    if (client == NULL) {
        fprintf(stderr, "args:client is NULL\n");
        return 99;
    }

    clientAddrLen = sizeof(*client->addr);

    if ((client->sock = accept(server->sock, (struct sockaddr *)client->addr, &clientAddrLen)) < 0) {
        perror("accept(2)");
        return 5;
    }

    return 0;
}
