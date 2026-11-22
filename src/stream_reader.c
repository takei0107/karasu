#include "./stream_reader.h"

static ssize_t stream_reader_read_line_internal(StreamReader *reader);
static char *alloc_stream_reader_buffer(size_t bufSize);
static String *_stream_reader_read_line(StreamReader *reader);
static String *_stream_reader_read_line_exclude_line_break(StreamReader *reader);
static bool stream_reader_next_is_cr(StreamReader *reader);
static bool stream_reader_next_is_lf(StreamReader *reader);
static bool stream_reader_next_is_eof(StreamReader *reader);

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

bool stream_reader_reached_eof(StreamReader *reader)
{
    return reader->reached_eof;
}

void stream_reader_skip(StreamReader *reader)
{
    fgetc(reader->stream);
}

static bool stream_reader_next_is_cr(StreamReader *reader)
{
    int c;

    c = fgetc(reader->stream);
    if (c != EOF) {
        ungetc(c, reader->stream);
    }

    return c == CR;
}

static bool stream_reader_next_is_lf(StreamReader *reader)
{
    int c;

    c = fgetc(reader->stream);
    if (c != EOF) {
        ungetc(c, reader->stream);
    }

    return c == LF;
}

static bool stream_reader_next_is_eof(StreamReader *reader)
{
    int c;

    c = fgetc(reader->stream);
    if (c != EOF) {
        ungetc(c, reader->stream);
    }

    return c == EOF;
}

ssize_t stream_reader_fill_buf(StreamReader *reader)
{
    size_t nread;

    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return -1;
    }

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

    if (nread > SSIZE_MAX) {
        fprintf(stderr, "overflow\n");
        return -1;
    }

    return (ssize_t)nread;
}

static ssize_t stream_reader_read_line_internal(StreamReader *reader)
{
    size_t nget;
    int c;

    if (reader->bufSize == 0) {
        return 0;
    }

    nget = 0;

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

        if (c == CR || c == LF) {
            break;
        }

    }

    return nget;
}

static String *_stream_reader_read_line(StreamReader *reader)
{
    ssize_t nread;
    String *line;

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

static bool next_is_cr_or_lf_eof(StreamReader *reader) {
    return stream_reader_next_is_cr(reader)
        || stream_reader_next_is_lf(reader)
        || stream_reader_next_is_eof(reader);
}

static String *_stream_reader_read_line_exclude_line_break(StreamReader *reader)
{
    size_t len;
    ssize_t nread;
    char *crp, *lfp;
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

    if ((crp = memchr(reader->buf, CR, nread)) == NULL) {
        lfp = memchr(reader->buf, LF, nread);
    }

    if (crp == NULL && lfp == NULL) {
        if (nread == reader->bufSize) {
            // error when next byte is CR nor LF nor EOF
            if (!next_is_cr_or_lf_eof(reader)) {
                fprintf(stderr, "input size exceeds the maximum line length\n");
                return NULL;
            }
            // skip when next byte is CR
            if (stream_reader_next_is_cr(reader)) {
                stream_reader_skip(reader);
            }
            // skip when next byte is CR or LF or EOF
            if (next_is_cr_or_lf_eof(reader)) {
                stream_reader_skip(reader);
            }
        }
        len = nread;
    }

    if (crp != NULL) {
        if (stream_reader_next_is_lf(reader)) {
            stream_reader_skip(reader);
        }
        len = crp - reader->buf;
    } else if (lfp != NULL) {
        len = lfp - reader->buf;
    }

    if ((line = create_string_from_buf(reader->buf, len)) == NULL) {
        fprintf(stderr, "create_string_from_buf() failed\n");
        return NULL;
    }

    return line;
}

String *stream_reader_read_line(StreamReader *reader, bool exclude_line_break)
{
    String *line;

    if (reader == NULL) {
        fprintf(stderr, "args:reader is NULL\n");
        return NULL;
    }

    if (exclude_line_break) {
        if ((line = _stream_reader_read_line_exclude_line_break(reader)) == NULL) {
            fprintf(stderr, "_stream_reader_read_line_exclude_line_break() failed\n");
        }
    } else {
        if ((line = _stream_reader_read_line(reader)) == NULL) {
            fprintf(stderr, "_stream_reader_read_line() failed\n");
        }
    }

    return line;
}
