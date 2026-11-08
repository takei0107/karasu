#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <unistd.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <arpa/inet.h>

#define SERVER_PORT 8080
#define BACKLOG 10

int main()
{
    int serverSock, clientSock;
    struct sockaddr_in serverAddr, clientAddr;
    socklen_t clientAddrLen;

    if ((serverSock = socket(AF_INET, SOCK_STREAM, 0)) < 0) {
        perror("socket(2) failed");
        exit(2);
    }
    printf("socket created\n");

    memset(&serverAddr, 0, sizeof(serverAddr));
    serverAddr.sin_family = AF_INET;
    serverAddr.sin_addr.s_addr = htonl(INADDR_ANY);
    serverAddr.sin_port = htons(SERVER_PORT);

    if (bind(serverSock, (struct sockaddr *)&serverAddr, sizeof(serverAddr)) < 0) {
        perror("bind(2) failed");
        exit(3);
    }
    printf("binding OK\n");

    if (listen(serverSock, BACKLOG) < 0) {
        perror("listen(2) failed");
        exit(4);
    }
    printf("listening start\n");

    clientAddrLen = sizeof(clientAddr);
    if ((clientSock = accept(serverSock, (struct sockaddr *)&clientAddr, &clientAddrLen)) < 0) {
        perror("accept(2) failed");
        exit(5);
    }
    printf("accepted\n");
    if (close(clientSock) < 0) {
        perror("close(2) failed");
        exit(99);
    }

    if (close(serverSock) < 0) {
        perror("close(2) failed");
        exit(99);
    }

    return 0;
}
