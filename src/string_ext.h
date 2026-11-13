#ifndef STRING_EXT_H
#define STRING_EXT_H

#include "./karasu.h"

// struct that guarantees a null-terminated string
struct string_t {
    char *buf;
    // buffer size(string length + null byte)
    size_t bufSize;
    // string length
    size_t len;
};
typedef struct string_t String;

String *create_string_from_buf(const char *buf, size_t len);
void free_string(String *s);

size_t string_length(const String *s);
char string_last_char(const String *s);

#endif
