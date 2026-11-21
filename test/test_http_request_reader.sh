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
    String *line;

    ctx = &(HttpContext) {
      .request_stream = stdin,
      .status_code = 0,
      .is_initialized = true,
    };

    reader = create_http_request_reader(ctx, bufSize);
    assert(reader != NULL);
    
    line = http_request_reader_read_line(reader, ctx, false);
    assert(line != NULL);
    assert(ctx->status_code == 0);
    assert(string_compare_str(line, "ABCDE\n") == 0);

    line = http_request_reader_read_line(reader, ctx, true);
    assert(line != NULL);
    assert(ctx->status_code == 0);
    assert(string_compare_str(line, "DEF") == 0);

    line = http_request_reader_read_line(reader, ctx, true);
    assert(line == NULL);
    assert(ctx->status_code == 0);
  }
EOF

  exec_test_bin <<'EOF'
ABCDE
DEF
EOF
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_http_request_reader \
  test_read_request_line
