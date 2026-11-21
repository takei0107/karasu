#!/bin/bash

source test/common/common.sh

test_create_http_context() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "http_context.c"
  #include <assert.h>

  int main() {
    HttpContext *ctx;

    ctx = create_http_context();
    assert(ctx != NULL);
    assert(!ctx->is_initialized);
  }
EOF

  exec_test_bin
}

test_http_context_init() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include <assert.h>

  int main() {
    HttpContext *ctx;
    HttpContextInitParam *param = &(HttpContextInitParam) {
      .request_stream = stdin,
    };

    ctx = create_http_context();
    assert(ctx != NULL);

    assert(http_context_init(ctx, param) == KARASU_OK);
    assert(ctx->request_stream = param->request_stream);
    assert(ctx->status_code == 0);
    assert(ctx->is_initialized);
  }
EOF

  exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_http_context \
  test_http_context_init
