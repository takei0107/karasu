#ifndef IO_H
#define IO_H

#include "./karasu.h"

#define LF '\n'
#define LFSTRING "\n"

ssize_t get_line_stored_null_byte(FILE *stream, char buf[], size_t bufSize, bool *next_is_lf);
ssize_t get_line_excluded_lf(FILE *stream, char buf[], size_t bufSize, bool *next_is_lf);

#endif
