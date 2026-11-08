#include "./karasu.h"
#include "./server.h"

#define SERVER_PORT 8080
#define BACKLOG 10

#define RECV_BUF_SIZE 1024
#define SEND_BUF_SIZE 1024

int main()
{
    char recvBuf[RECV_BUF_SIZE], sendBuf[SEND_BUF_SIZE];
    char *sendMsg;
    int result, serverSock, clientSock;
    size_t sendLen;
    ssize_t recvSize;
    struct sockaddr_in serverAddr, clientAddr;

    if ((serverSock = make_server_socket()) < 0) {
        perror("make_server_socket() failed");
        exit(2);
    }
    printf("socket created\n");

    if ((result = prepare_server_address(&serverAddr, SERVER_PORT)) != 0) {
        fprintf(stderr, "prepare_server_address() failed\n");
        exit(result);
    }

    if ((result = bind_socket(serverSock, &serverAddr)) != 0) {
        fprintf(stderr, "bind_socket() failed\n");
        exit(result);
    }
    printf("binding OK\n");

    if ((result = start_listening(serverSock, BACKLOG)) != 0) {
        fprintf(stderr, "start_listening() failed\n");
        exit(result);
    }
    printf("listening start\n");

    if ((result = wait_until_accepted(serverSock, &clientSock, &clientAddr)) != 0) {
        fprintf(stderr, "wait_until_accepted() failed\n");
        exit(result);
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
        exit(98);
    }

    if (close(serverSock) < 0) {
        perror("close(2) failed");
        exit(99);
    }

    return 0;
}
