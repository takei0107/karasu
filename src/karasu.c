#include "./karasu.h"
#include "./server.h"
#include "./client.h"

#define SERVER_PORT 8080
#define BACKLOG 10

#define RECV_BUF_SIZE 1024
#define SEND_BUF_SIZE 1024

int main()
{
    char sendBuf[SEND_BUF_SIZE];
    char *sendMsg;
    int result;
    size_t sendLen;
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

    if ((client = create_client(RECV_BUF_SIZE)) == NULL) {
        fprintf(stderr, "create_client() failed\n");
        exit(99);
    }

    if ((result = server_wait_until_accepted(server, client)) != 0) {
        fprintf(stderr, "server_wait_until_accepted() failed\n");
        exit(result);
    }
    printf("accepted\n");

    if ((result = client_recv_message(client)) != 0) {
        fprintf(stderr, "client_recv_message() failed\n");
        exit(result);
    }
    client->recvBuf[client->recvBufSize] = '\0';
    printf("received=%s\n", client->recvBuf);

    sendMsg = "karasu";
    strcpy(sendBuf, sendMsg);
    sendLen = strlen(sendMsg);
    if ((result = client_send_message(client, sendBuf, sendLen)) != 0) {
        fprintf(stderr, "client_send_message() failed\n");
        exit(result);
    }

    if (close(client->sock) < 0) {
        perror("close(2) failed");
        exit(98);
    }

    if (close(server->sock) < 0) {
        perror("close(2) failed");
        exit(98);
    }

    return 0;
}
