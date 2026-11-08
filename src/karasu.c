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

#define RECV_BUF_SIZE 1024
#define SEND_BUF_SIZE 1024

int main()
{
    char recvBuf[RECV_BUF_SIZE], sendBuf[SEND_BUF_SIZE];
    char *sendMsg;
    int serverSock, clientSock;
    size_t sendLen;
    ssize_t recvSize;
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

    if ((recvSize = recv(clientSock, recvBuf, RECV_BUF_SIZE, 0)) < 0) {
        perror("recv(2) failed");
        exit(6);
    }
    recvBuf[recvSize] = '\0';
    printf("received=%s\n", recvBuf);

    sendMsg = "karasu";
    strcpy(sendBuf, sendMsg);
    sendLen = strlen(sendMsg);
    if (send(clientSock, sendBuf, sendLen, 0) != sendLen) {
        perror("send(2) failed");
        exit(7);
    }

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
