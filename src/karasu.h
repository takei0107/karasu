#ifndef KARASU_H
#define KARASU_H

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <stdarg.h>

#include <error.h>
#include <errno.h>

#include <limits.h>

#include <unistd.h>

#include <string.h>

typedef unsigned int karasu_result_int;
#define KARASU_OK (karasu_result_int)0
#define KARASU_NG (karasu_result_int)1

#define CR '\r'
#define LF '\n'
#define CRLF "\r\n"

#endif
