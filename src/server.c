#include "./server.h"

int make_server_socket()
{
    int sock;

    if ((sock = socket(AF_INET, SOCK_STREAM, 0)) < 0) {
        perror("socket(2) failed");
        return -1;
    }

    return sock;
}

int prepare_server_address(struct sockaddr_in *addr, unsigned short port)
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

int bind_socket(int sock, struct sockaddr_in *addr)
{
    if (addr == NULL) {
        fprintf(stderr, "args:addr is NULL\n");
        return 99;
    }

    if (bind(sock, (struct sockaddr *)addr, sizeof(*addr)) < 0) {
        perror("bind(2) failed");
        return 3;
    }

    return 0;
}

int start_listening(int sock, int backlog)
{
    if (listen(sock, backlog) < 0) {
        perror("listen(2) failed");
        return 4;
    }

    return 0;
}

int wait_until_accepted(int sock, int *clientSock, struct sockaddr_in *clientAddr)
{
    socklen_t clientAddrLen;

    if (clientAddr == NULL) {
        fprintf(stderr, "args:clientAddr is NULL\n");
        return 99;
    }

    clientAddrLen = sizeof(clientAddr);
    if ((*clientSock = accept(sock, (struct sockaddr *)clientAddr, &clientAddrLen)) < 0) {
        perror("accept(2) failed");
        return 5;
    }

    return 0;
}
