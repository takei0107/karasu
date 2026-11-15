#include "./io.h"

ssize_t get_line_stored_null_byte(FILE *stream, char buf[], size_t bufSize, bool *next_is_lf)
{
    size_t nget, max;
    int c;

    if (bufSize == 0) {
        return 0;
    }

    memset(buf, 0, bufSize);

    max = bufSize - 1;
    nget = 0;
    *next_is_lf = false;

    while (nget < max) {
        c = fgetc(stream);

        if (c == EOF) {
            if (feof(stream)) {
                if (nget > 0) {
                    break;
                }
            } else {
                perror("fgetc(3)");
            }
            return c;
        }

        buf[nget++] = c;

        if (c == LF) {
            break;
        }

    }

    c = fgetc(stream);

    if (c == LF) {
        *next_is_lf = true;
    }

    ungetc(c, stream);

    return nget;
}

ssize_t get_line_excluded_lf(FILE *stream, char buf[], size_t bufSize, bool *next_is_lf)
{
    size_t untilLFLen;
    ssize_t len;

    if ((len = get_line_stored_null_byte(stream, buf, bufSize, next_is_lf)) < 0) {
        if (len != EOF) {
            fprintf(stderr, "get_line_stored_null_byte() failed\n");
            return -1;
        }

        len = 0;
    }

    untilLFLen = strcspn(buf, LFSTRING);

    if (len > 0 && untilLFLen == len) {
        // LF is not exist in buf
        if (!*next_is_lf) {
            fprintf(stderr, "input size exceeds the maximum line length\n");
            return -1;
        }
    } else {
        buf[untilLFLen] = '\0';
        len -= (len - untilLFLen);
    }

    return len;
}

