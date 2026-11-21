#!/bin/bash

source test/common/common.sh

test_create_http_request_reader() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "stream_reader.c"
  #include "http_request_reader.c"
  #include "http_context.c"
  #include <assert.h>

  int main() {
    HttpContext *ctx;
    HttpRequestReader *reader;
    size_t bufSize = 10;

    ctx = &(HttpContext) {
      .request_stream = stdin,
      .status_code = 0,
      .is_initialized = true,
    };

    reader = create_http_request_reader(ctx, bufSize);
    assert(reader != NULL);
    assert(reader->stream_reader != NULL);
  }
EOF

  exec_test_bin
}

test_read_request_line() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "stream_reader.c"
  #include "http_request_reader.c"
  #include "http_context.c"
  #include <assert.h>

  int main() {
    HttpRequestReader *reader;
    HttpContext *ctx;
    size_t bufSize = 10;

    ctx = &(HttpContext) {
      .request_stream = stdin,
      .status_code = 0,
      .is_initialized = true,
    };

    reader = create_http_request_reader(ctx, bufSize);
    assert(reader != NULL);

    assert(http_request_reader_read_line(reader, ctx) == KARASU_OK);
  }
EOF

  exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_http_request_reader \
  test_read_request_line
