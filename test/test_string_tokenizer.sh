#!/bin/bash

source test/common/common.sh

test_create_string_tokenizer() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = "abcdefg";
  char delm = ',';
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, delm)) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(t->s == s);
  assert(t->delimiter == delm);
  assert(t->p == s->buf);
  assert(t->endWithDelimiter == false);
  assert(t->finished == false);
}
EOF

  exec_test_bin
}

test_empty_string() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = "";
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(string_tokenizer_has_next(t) == false);

}
EOF

  exec_test_bin
}

test_tokenizable_string() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = "abc,defg,hijkl";
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(t->endWithDelimiter == false);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "abc") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "defg") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "hijkl") == 0);
  assert(t->finished == true);
  assert(string_tokenizer_has_next(t) == false);
  assert(string_tokenizer_next(t) == NULL);

}
EOF

  exec_test_bin
}

test_delimiter_sequence() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = "abc,,,defg,hijkl";
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "abc") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "defg") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "hijkl") == 0);
  assert(string_tokenizer_has_next(t) == false);
  assert(string_tokenizer_next(t) == NULL);

}
EOF

  exec_test_bin
}

test_start_at_delimiter() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = ",abc,defg,hijkl";
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "abc") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "defg") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "hijkl") == 0);
  assert(string_tokenizer_has_next(t) == false);
  assert(string_tokenizer_next(t) == NULL);

}
EOF

  exec_test_bin
}

test_only_one_delimiter() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = ",";
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(t->endWithDelimiter == true);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(t->finished);
  assert(string_tokenizer_has_next(t) == false);

}
EOF

  exec_test_bin
}

test_only_delimiter_sequence() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = ",,,";
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(t->endWithDelimiter == true);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(t->finished);
  assert(string_tokenizer_has_next(t) == false);

}
EOF

  exec_test_bin
}

test_char_in_delimiters() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "string_tokenizer.c"
#include "string_ext.c"
#include <assert.h>

int main()
{
  StringTokenizer *t;
  char *buf = ",abc,";
  size_t len = strlen(buf);
  String *s = &(String){
    .buf = buf,
    .bufSize = len + 1,
    .len = len,
    .buf_endp = buf + len,
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "abc") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(t->finished);
  assert(string_tokenizer_has_next(t) == false);

}
EOF

  exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_string_tokenizer \
  test_empty_string \
  test_tokenizable_string \
  test_delimiter_sequence \
  test_start_at_delimiter \
  test_only_one_delimiter \
  test_only_delimiter_sequence \
  test_char_in_delimiters

