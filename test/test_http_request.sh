#!/bin/bash

source test/common/common.sh

test_create_http_request() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    HttpRequest *req;

    req = create_http_request();
    assert(req != NULL);
    assert(req->request_line != NULL);
  }
EOF

  exec_test_bin
}

test_parse_method() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "GET /test HTTP/1.1";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_method(tok, request_line, ctx) == KARASU_OK);
    assert(string_compare_str(request_line->method, "GET") == 0);
}

EOF

  exec_test_bin
}

test_parse_invalid_method() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "INVALID /test HTTP/1.1";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_method(tok, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_parse_method_with_empty_line() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_method(tok, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_parse_uri() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "/test HTTP/1.1";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_uri(tok, request_line, ctx) == KARASU_OK);
    assert(string_compare_str(request_line->uri, "/test") == 0);
}

EOF

  exec_test_bin
}

test_parse_http_version() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "HTTP/1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_http_version(tok, request_line, ctx) == KARASU_OK);
    assert(string_compare_str(request_line->http_version, "1.0") == 0);
}

EOF

  exec_test_bin
}

test_invalid_http_version_1() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "HTTPS/1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_http_version(tok, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_invalid_http_version_2() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "HTTP:1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_http_version(tok, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_invalid_http_version_3() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "HTTP/1.00";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
    };
    StringTokenizer *tok = &(StringTokenizer) {
      .s = str,
      .delimiter = ' ',
      .p = str->buf,
      .endWithDelimiter = false,
      .finished = false,
    };
    struct request_line_t *request_line = &(struct request_line_t) {
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_http_version(tok, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_parse_request_line() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "GET /test HTTP/1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
      .buf_endp = buf + strlen(buf),
    };
    struct request_line_t *request_line = &(struct request_line_t){
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_request_line(str, request_line, ctx) == KARASU_OK);
    assert(http_context_status_code(ctx) == 0);
    assert(string_compare_str(request_line->method, "GET") == 0);
    assert(string_compare_str(request_line->uri, "/test") == 0);
    assert(string_compare_str(request_line->http_version, "1.0") == 0);
}

EOF

  exec_test_bin
}

test_parse_request_line_invalid_method() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "ABCD /test HTTP/1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
      .buf_endp = buf + strlen(buf),
    };
    struct request_line_t *request_line = &(struct request_line_t){
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_request_line(str, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_parse_request_line_invalid_method() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "ABCD /test HTTP/1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
      .buf_endp = buf + strlen(buf),
    };
    struct request_line_t *request_line = &(struct request_line_t){
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_request_line(str, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_parse_request_line_invalid_http_version_1() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "GET /test HTTPS/1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
      .buf_endp = buf + strlen(buf),
    };
    struct request_line_t *request_line = &(struct request_line_t){
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_request_line(str, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF
  
  exec_test_bin
}

test_parse_request_line_invalid_http_version_2() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "GET /test HTTP:1.0";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
      .buf_endp = buf + strlen(buf),
    };
    struct request_line_t *request_line = &(struct request_line_t){
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_request_line(str, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_parse_request_line_invalid_http_version_3() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "GET /test HTTP/1.00";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
      .buf_endp = buf + strlen(buf),
    };
    struct request_line_t *request_line = &(struct request_line_t){
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_request_line(str, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

test_parse_request_line_extract_token() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
  #include "string_ext.c"
  #include "string_tokenizer.c"
  #include "stream_reader.c"
  #include "http_context.c"
  #include "http_request_reader.c"
  #include "http_request.c"
  #include <assert.h>

  int main() {
    char *buf = "GET /test HTTP/1.0 a";
    String *str = &(String) {
      .buf = buf,
      .bufSize = strlen(buf) + 1,
      .len = strlen(buf),
      .buf_endp = buf + strlen(buf),
    };
    struct request_line_t *request_line = &(struct request_line_t){
      .method = NULL,
      .uri = NULL,
      .http_version = NULL,
    };
    HttpContext *ctx = &(HttpContext) {
      .request_stream = NULL,
      .status_code = 0,
      .is_initialized = true,
    };

    assert(parse_request_line(str, request_line, ctx) == KARASU_NG);
    assert(http_context_status_code(ctx) == HTTP_STATUS_400_BAD_REQUEST);
}

EOF

  exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_parse_method \
  test_parse_invalid_method \
  test_parse_method_with_empty_line \
  test_parse_uri \
  test_parse_http_version \
  test_invalid_http_version_1 \
  test_invalid_http_version_2 \
  test_invalid_http_version_3 \
  test_parse_request_line \
  test_parse_request_line_invalid_method \
  test_parse_request_line_invalid_http_version_1 \
  test_parse_request_line_invalid_http_version_2 \
  test_parse_request_line_invalid_http_version_3 \
  test_parse_request_line_extract_token

