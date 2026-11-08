#ifndef SERVER_H
#define SERVER_H

#include "./karasu.h"

#include <unistd.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <arpa/inet.h>

int make_server_socket();
int prepare_server_address(struct sockaddr_in *addr, unsigned short port);
int bind_socket(int sock, struct sockaddr_in *addr);
int start_listening(int sock, int backlog);
int wait_until_accepted(int sock, int *clientSock, struct sockaddr_in *clientAddr);

#endif
