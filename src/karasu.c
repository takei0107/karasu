#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <netinet/tcp.h>

int main()
{
    int sock;

    if ((sock = socket(AF_INET, SOCK_STREAM, 0)) < 0) {
        perror("socket(2) failed");
        exit(2);
    }

    if (close(sock) < 0) {
        perror("close(2) failed");
        exit(3);
    }

    return 0;
}
