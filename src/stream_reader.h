#ifndef IO_H
#define IO_H

#include "./string_ext.h"

struct stream_reader_t {
    FILE *stream;
    char *buf;
    size_t bufSize;
    bool reached_eof;
};
typedef struct stream_reader_t StreamReader;

StreamReader *create_stream_reader(FILE *stream, size_t bufSize);
void free_stream_reader(StreamReader *reader);

void stream_reader_skip(StreamReader *reader);

ssize_t stream_reader_fill_buf(StreamReader *reader);
// read one line to buf, then stored null bytes into remaining buffer
// if next byte to read is LF, then next_is_lf is true else false
String *stream_reader_read_line(StreamReader *reader, bool exclude_lf);

bool stream_reader_reached_eof(StreamReader *reader);

#endif
