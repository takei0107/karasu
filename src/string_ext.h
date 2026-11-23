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
    // pointer to buf + len
    char *buf_endp;
};
typedef struct string_t String;

String *create_string_from_buf(const char *buf, size_t len);
void free_string(String *s);

char *string_to_str(const String *s);
size_t string_length(const String *s);
char string_last_char(const String *s);

bool string_compare_str(const String *s1, const char *s2);
char *string_strstr_str(const String *s1, const char *s2);

#endif
