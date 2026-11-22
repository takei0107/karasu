#ifndef KARASU_H
#define KARASU_H

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>

#include <limits.h>

#include <unistd.h>

#include <string.h>

typedef signed int karasu_result_int;
#define KARASU_OK (karasu_result_int)0
#define KARASU_NG (karasu_result_int)-1

#define CR '\r'
#define LF '\n'
#define CRLF "\r\n"

#endif
