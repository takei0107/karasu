#include "./string_ext.h"

static char *alloc_string_buffer(size_t bufSize)
{
    char *buf;

    if ((buf = (char *)malloc(sizeof(char) * bufSize)) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    return buf;
}

String *create_string_from_buf(const char *buf, size_t len)
{
    String *str;
    size_t bufSize, s_len;

    if ((str = (String *)malloc(sizeof(String))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }
    str->bufSize = str->len = 0;

    bufSize = len + 1;
    if ((str->buf = alloc_string_buffer(bufSize)) == NULL) {
        fprintf(stderr, "alloc_string_buffer() failed\n");
        return NULL;
    }

    memcpy(str->buf, buf, len);
    str->buf[len] = '\0';

    if ((s_len = strlen(str->buf)) != len) {
        fprintf(stderr, "invalid string length\n");
        free(str);
        return NULL;
    }

    str->bufSize = bufSize;
    str->len = s_len;
    str->buf_endp = str->buf + str->len;

    return str;
}

void free_string(String *s)
{
    if (s == NULL) {
        fprintf(stderr, "args:s is NULL\n");
        return;
    }

    free(s->buf);
    free(s);

    return;
}

size_t string_length(const String *s)
{
    return s->len;
}

char string_last_char(const String *s)
{
    if (s->len == 0) {
        return '\0';
    } else {
        return s->buf[s->len-1];
    }
}

bool string_compare_str(const String *s1, const char *s2)
{
    return strcmp(s1->buf, s2);
}

char *string_strstr_str(const String *s1, const char *s2)
{
    return strstr(s1->buf, s2);
}

char *string_to_str(const String *s)
{
    return s->buf;
}
