#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <arpa/inet.h>

#define SERVER_PORT 8080
#define BACKLOG 10

int main()
{
    int sock;
    struct sockaddr_in addr;

    if ((sock = socket(AF_INET, SOCK_STREAM, 0)) < 0) {
        perror("socket(2) failed");
        exit(2);
    }

    memset(&addr, 0, sizeof(addr));
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_ANY);
    addr.sin_port = SERVER_PORT;

    if (bind(sock, (struct sockaddr *)&addr, sizeof(addr)) < 0) {
        perror("bind(2) failed");
        exit(3);
    }

    if (listen(sock, BACKLOG) < 0) {
        perror("listen(2) failed");
        exit(4);
    }

    if (close(sock) < 0) {
        perror("close(2) failed");
        exit(99);
    }

    return 0;
}
