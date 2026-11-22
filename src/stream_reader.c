#include "./stream_reader.h"
static ssize_t stream_reader_read_line_internal(StreamReader *reader);
static void stream_reader_store_next_is_lf(StreamReader *reader);
static char *alloc_stream_reader_buffer(size_t bufSize);
static String *_stream_reader_read_line(StreamReader *reader);
static String *_stream_reader_read_line_excluded_lf(StreamReader *reader);

static char *alloc_stream_reader_buffer(size_t bufSize)
{
    char *buf;

    if ((buf = (char *)malloc(sizeof(char) * bufSize)) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    return buf;
}

StreamReader *create_stream_reader(FILE *stream, size_t bufSize)
{
    StreamReader *reader;

    if (stream == NULL) {
        fprintf(stderr, "args:stream is NULL\n");
        return NULL;
    }

    if ((reader = (StreamReader *)malloc(sizeof(StreamReader))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    if ((reader->buf = alloc_stream_reader_buffer(bufSize)) == NULL) {
        fprintf(stderr, "alloc_stream_reader_buffer() failed\n");
        return NULL;
    }

    reader->stream = stream;
    reader->bufSize = bufSize;
    reader->next_is_lf = false;
    reader->reached_eof = false;

    return reader;
}

void free_stream_reader(StreamReader *reader)
{
    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return;
    }

    free(reader->buf);
    free(reader);

    return;
}

ssize_t stream_reader_fill_buf(StreamReader *reader)
{
    size_t nread;

    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return -1;
    }

    reader->next_is_lf = false;

    if (reader->bufSize == 0) {
        return 0;
    }

    if ((nread = fread(reader->buf, sizeof(char), reader->bufSize, reader->stream)) < reader->bufSize) {
        if (feof(reader->stream)) {
            reader->reached_eof = true;
        } else {
            perror("fread(3)");
            return -1;
        }

    }

    if (!reader->reached_eof) {
        stream_reader_store_next_is_lf(reader);
    }

    if (nread > SSIZE_MAX) {
        fprintf(stderr, "overflow\n");
        return -1;
    }

    return (ssize_t)nread;
}

static void stream_reader_store_next_is_lf(StreamReader *reader)
{
    int c;

    c = fgetc(reader->stream);

    if (c == LF) {
        reader->next_is_lf = true;
    }

    ungetc(c, reader->stream);
}

static ssize_t stream_reader_read_line_internal(StreamReader *reader)
{
    size_t nget;
    int c;

    if (reader->bufSize == 0) {
        return 0;
    }

    nget = 0;
    reader->next_is_lf = false;

    while (!reader->reached_eof && nget < reader->bufSize) {
        c = fgetc(reader->stream);

        if (c == EOF) {
            if (feof(reader->stream)) {
                reader->reached_eof = true;
                break;
            } else {
                perror("fgetc(3)");
            }
            return -1;
        }

        reader->buf[nget++] = c;

        if (c == LF) {
            break;
        }

    }

    if (!reader->reached_eof) {
        stream_reader_store_next_is_lf(reader);
    }

    return nget;
}

static String *_stream_reader_read_line(StreamReader *reader)
{
    ssize_t nread;
    String *line;

    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return NULL;
    }

    if ((nread = stream_reader_read_line_internal(reader)) <= 0) {
        if (nread < 0) {
            fprintf(stderr, "stream_reader_read_line_internal() failed\n");
        }
        // EOF
        return NULL;
    }

    if ((line = create_string_from_buf(reader->buf, nread)) == NULL) {
        fprintf(stderr, "create_string_from_buf() failed\n");
        return NULL;
    }

    return line;
}

static String *_stream_reader_read_line_excluded_lf(StreamReader *reader)
{
    size_t len;
    ssize_t nread;
    char *lfp;
    String *line;

    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return NULL;
    }

    if ((nread = stream_reader_read_line_internal(reader)) <= 0) {
        if (nread < 0) {
            fprintf(stderr, "stream_reader_read_line_internal() failed\n");
        }
        // EOF
        return NULL;
    }

    if ((lfp = memchr(reader->buf, LF, nread)) == NULL) {
        if (nread == reader->bufSize) {
            if (!reader->next_is_lf) {
                fprintf(stderr, "input size exceeds the maximum line length\n");
                return NULL;
            }
        }
        len = nread;
    } else {
        len = lfp - reader->buf;
    }

    if ((line = create_string_from_buf(reader->buf, len)) == NULL) {
        fprintf(stderr, "create_string_from_buf() failed\n");
        return NULL;
    }

    return line;
}

String *stream_reader_read_line(StreamReader *reader, bool exclude_lf)
{
    String *line;

    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return NULL;
    }

    if (exclude_lf) {
        if ((line = _stream_reader_read_line_excluded_lf(reader)) == NULL) {
            fprintf(stderr, "_stream_reader_read_line_excluded_lf failed\n");
        }
    } else {
        if ((line = _stream_reader_read_line(reader)) == NULL) {
            fprintf(stderr, "_stream_reader_read_line() failed\n");
        }
    }

    return line;
}

bool stream_reader_reached_eof(StreamReader *reader)
{
    return reader->reached_eof;
}
