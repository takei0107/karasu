#!/bin/bash

source test/common/common.sh

test_create_stream_reader() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 10;

  reader = create_stream_reader(stdin, bufSize);

  assert(reader != NULL);
  assert(reader->stream == stdin);
  assert(reader->bufSize == bufSize);
  assert(!reader->next_is_lf);
  assert(!reader->reached_eof);
}
EOF

  exec_test_bin
}

test_create_stream_reader_empty_buffer() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 0;

  reader = create_stream_reader(stdin, bufSize);

  assert(reader != NULL);
  assert(reader->stream == stdin);
  assert(reader->bufSize == bufSize);
  assert(!reader->next_is_lf);
  assert(!reader->reached_eof);
}
EOF

  exec_test_bin
}

test_stream_reader_fill_buf() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 10;
  ssize_t nread;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 6);
  assert(!reader->next_is_lf);
  assert(reader->reached_eof);
}
EOF

  exec_test_bin <<'EOF'
ABCDE
EOF
}

test_stream_reader_fill_buf_just_buffer_size() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 6;
  ssize_t nread;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  nread = stream_reader_fill_buf(reader);
  assert(nread == bufSize);
  assert(!reader->next_is_lf);
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 0);
  assert(!reader->next_is_lf);
  assert(reader->reached_eof);
}
EOF

  exec_test_bin <<'EOF'
ABCDE
EOF
}

test_stream_reader_fill_buf_exceed_buffer_size() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 3;
  ssize_t nread;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  nread = stream_reader_fill_buf(reader);
  assert(nread == bufSize);
  assert(!reader->next_is_lf);
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == bufSize);
  assert(!reader->next_is_lf);
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 0);
  assert(!reader->next_is_lf);
  assert(reader->reached_eof);
}
EOF

  exec_test_bin <<'EOF'
ABCDE
EOF
}

test_next_is_lf() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 3;
  ssize_t nread;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  nread = stream_reader_fill_buf(reader);
  assert(nread == bufSize);
  assert(reader->next_is_lf);
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == bufSize);
  assert(reader->next_is_lf);
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 1);
  assert(!reader->next_is_lf);
  assert(reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 0);
  assert(!reader->next_is_lf);
  assert(reader->reached_eof);
}
EOF

  exec_test_bin <<'EOF'
ABC
DE
EOF
}

test_empty_input() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 3;
  ssize_t nread;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 0);
  assert(!reader->next_is_lf);
  assert(reader->reached_eof);
}
EOF

  printf '' | exec_test_bin
}

test_read_line() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 10;
  String *line;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  line = _stream_reader_read_line(reader);
  assert(line != NULL);
  assert(!reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCDEFG\n") == 0);

  line = _stream_reader_read_line(reader);
  assert(line != NULL);
  assert(!reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "HIJK\n") == 0);

  line = _stream_reader_read_line(reader);
  assert(line == NULL);
  assert(!reader->next_is_lf);
  assert(stream_reader_reached_eof(reader));
}
EOF

  exec_test_bin <<'EOF'
ABCDEFG
HIJK
EOF
}

test_read_line_just_buffer_size() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 5;
  String *line;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  line = _stream_reader_read_line(reader);
  assert(line != NULL);
  assert(!reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCD\n") == 0);

  line = _stream_reader_read_line(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
  assert(!reader->next_is_lf);
}
EOF

  exec_test_bin <<'EOF'
ABCD
EOF
}

test_read_line_exclude_lf() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 10;
  String *line;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  line = _stream_reader_read_line_excluded_lf(reader);
  assert(line != NULL);
  assert(!reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCDEFG") == 0);

  line = _stream_reader_read_line_excluded_lf(reader);
  assert(line != NULL);
  assert(!reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "HIJK") == 0);
}
EOF

  exec_test_bin <<'EOF'
ABCDEFG
HIJK
EOF
}

test_read_line_exclude_lf_just_buffer_size() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "stream_reader.c"
#include "string_ext.c"
#include <assert.h>

int main() {
  StreamReader *reader;
  size_t bufSize = 5;
  String *line;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  line = _stream_reader_read_line_excluded_lf(reader);
  assert(line != NULL);
  assert(reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCDE") == 0);

  line = _stream_reader_read_line_excluded_lf(reader);
  assert(line != NULL);
  assert(!reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "") == 0);

  line = _stream_reader_read_line_excluded_lf(reader);
  assert(line != NULL);
  assert(!reader->next_is_lf);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "FGHI") == 0);

  line = _stream_reader_read_line_excluded_lf(reader);
  assert(line == NULL);
  assert(!reader->next_is_lf);
  assert(stream_reader_reached_eof(reader));
}
EOF

  exec_test_bin <<'EOF'
ABCDE
FGHI
EOF
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_stream_reader \
  test_create_stream_reader_empty_buffer \
  test_stream_reader_fill_buf \
  test_stream_reader_fill_buf_just_buffer_size \
  test_stream_reader_fill_buf_exceed_buffer_size \
  test_next_is_lf \
  test_empty_input \
  test_read_line \
  test_read_line_just_buffer_size \
  test_read_line_exclude_lf \
  test_read_line_exclude_lf_just_buffer_size

