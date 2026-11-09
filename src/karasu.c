#include "./karasu.h"
#include "./server.h"
#include "./client.h"

#define SERVER_PORT 8080
#define BACKLOG 10

#define RECV_BUF_SIZE 1024
#define SEND_BUF_SIZE 1024

int main()
{
    char recvBuf[RECV_BUF_SIZE], sendBuf[SEND_BUF_SIZE];
    char *sendMsg;
    int result;
    size_t sendLen;
    ssize_t recvSize;
    Server *server;
    Client *client;

    if ((server = create_server()) == NULL) {
        fprintf(stderr, "create_server() failed\n");
        exit(99);
    }

    if ((result = server_run(server, SERVER_PORT, BACKLOG)) != 0) {
        fprintf(stderr, "server_run() failed\n");
        exit(result);
    }

    if ((client = create_client()) == NULL) {
        fprintf(stderr, "create_client() failed\n");
        exit(99);
    }

    if ((result = server_wait_until_accepted(server, client)) != 0) {
        fprintf(stderr, "server_wait_until_accepted() failed\n");
        exit(result);
    }
    printf("accepted\n");

    if ((recvSize = recv(client->sock, recvBuf, RECV_BUF_SIZE, 0)) < 0) {
        perror("recv(2) failed");
        exit(6);
    }
    recvBuf[recvSize] = '\0';
    printf("received=%s\n", recvBuf);

    sendMsg = "karasu";
    strcpy(sendBuf, sendMsg);
    sendLen = strlen(sendMsg);
    if (send(client->sock, sendBuf, sendLen, 0) != sendLen) {
        perror("send(2) failed");
        exit(7);
    }

    if (close(client->sock) < 0) {
        perror("close(2) failed");
        exit(98);
    }

    if (close(server->sock) < 0) {
        perror("close(2) failed");
        exit(99);
    }

    return 0;
}
