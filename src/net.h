#ifndef NET_H
#define NET_H

#include "karasu.h"

#include <sys/socket.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <arpa/inet.h>

struct sockaddr_in *alloc_sockaddr_in();

#endif
