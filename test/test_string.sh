#!/bin/bash

source test/common/common.sh

test_create_string_from_valid_buffer() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_ext.c"
#include <assert.h>

int main()
{
  String *str;
  char *buf = "abcdefg";

  str = create_string_from_buf(buf, strlen(buf));
  assert(str != NULL);
  assert(strcmp(str->buf, buf) == 0);
  assert(str->bufSize == strlen(buf)+1);
  assert(strlen(buf) == string_length(str));
  assert(string_last_char(str) == buf[strlen(buf)-1]);
}
EOF

  exec_test_bin
}

test_create_string_from_invalid_buffer() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_ext.c"
#include <assert.h>

int main()
{
  String *str;
  char buf[] = {'a', 'b', 'c', '\0', 'd', 'e', '\0'};

  if ((str = create_string_from_buf(buf, sizeof(buf)/sizeof(buf[0])-1)) == NULL) {
    fprintf(stderr, "create_string_from_buf()\n");
  }

  assert(str == NULL);
}
EOF

  exec_test_bin
}

test_empty_char_sequence() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_ext.c"
#include <assert.h>

int main()
{
  String *str;
  char *buf = "";

  if ((str = create_string_from_buf(buf, strlen(buf))) == NULL) {
    fprintf(stderr, "create_string_from_buf()\n");
    exit(1);
  }

  assert(strlen(str->buf) == 0);
  assert(str->bufSize == 1);
  assert(str->len == 0);
  assert(string_last_char(str) == '\0');
}
EOF

  exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_string_from_valid_buffer \
  test_create_string_from_invalid_buffer \
  test_empty_char_sequence

