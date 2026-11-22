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
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 0);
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
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == bufSize);
  assert(!reader->reached_eof);

  nread = stream_reader_fill_buf(reader);
  assert(nread == 0);
  assert(reader->reached_eof);
}
EOF

  exec_test_bin <<'EOF'
ABCDE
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
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCDEFG\n") == 0);

  line = _stream_reader_read_line(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "HIJK\n") == 0);

  line = _stream_reader_read_line(reader);
  assert(line == NULL);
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
  size_t bufSize = 4;
  String *line;

  reader = create_stream_reader(stdin, bufSize);
  assert(reader != NULL);

  line = _stream_reader_read_line(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCD") == 0);

  line = _stream_reader_read_line(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "\n") == 0);

  line = _stream_reader_read_line(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  exec_test_bin <<'EOF'
ABCD
EOF
}

test_read_line_exclude_line_break() {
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

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCDEFG") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "HIJK") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  exec_test_bin <<'EOF'
ABCDEFG
HIJK
EOF
}

test_read_line_exclude_line_break_just_buffer_size() {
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

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCDE") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "FGHI") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  exec_test_bin <<'EOF'
ABCDE
FGHI
EOF
}

test_read_line_exclude_line_break_multi_pattern() {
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

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCDE") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "FGHIJ") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "KLMNO") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "PQRST") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "XYZ") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "hoge") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "fuga") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  printf "ABCDE\rFGHIJ\nKLMNO\r\nPQRST\nXYZ\rhoge\r\nfuga" | exec_test_bin
}

test_read_line_exclude_line_break_sequences() {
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

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "ABCD") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "FGHIJ") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  printf "ABCD\r\n\n\r\nFGHIJ" | exec_test_bin
}

test_read_line_exclude_line_break_only_lf() {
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

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  printf "\n" | exec_test_bin
}

test_read_line_exclude_line_break_only_cr() {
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

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  printf "\r" | exec_test_bin
}

test_read_line_exclude_line_break_only_crlf() {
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

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line != NULL);
  assert(!stream_reader_reached_eof(reader));
  assert(string_compare_str(line, "") == 0);

  line = _stream_reader_read_line_exclude_line_break(reader);
  assert(line == NULL);
  assert(stream_reader_reached_eof(reader));
}
EOF

  printf "\r\n" | exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_stream_reader \
  test_create_stream_reader_empty_buffer \
  test_stream_reader_fill_buf \
  test_stream_reader_fill_buf_just_buffer_size \
  test_stream_reader_fill_buf_exceed_buffer_size \
  test_empty_input \
  test_read_line \
  test_read_line_just_buffer_size \
  test_read_line_exclude_line_break \
  test_read_line_exclude_line_break_just_buffer_size \
  test_read_line_exclude_line_break_multi_pattern \
  test_read_line_exclude_line_break_sequences \
  test_read_line_exclude_line_break_only_lf \
  test_read_line_exclude_line_break_only_cr \
  test_read_line_exclude_line_break_only_crlf

