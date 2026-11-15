#!/bin/bash

set -e

BUILD_DIR=./build
BIN=$BUILD_DIR/karasu

TEST_BUILD_DIR=./test/build

SERVER_IP=127.0.0.1
SERVER_PORT=8080

test_server() {
  TEST_DATA="Test Data"
  EXPECTED="karasu"
  TIME_OUT_COUNT=3

  $BIN &
  pid=$!

  try_count=0
  listening_ready=0
  while [ $listening_ready -eq 0 ] ; do
    if ss -lntp | grep ":$SERVER_PORT" | grep -q "pid=$pid" ; then
      listening_ready=1
    else
      if [ $try_count -ge $TIME_OUT_COUNT ] ; then
        break
      fi
      try_count=$((try_count + 1))
      echo "wait until listening start (num of tries=$try_count)..."
      sleep 1
    fi
  done

  if [ $listening_ready -eq 1 ] ; then
    reply=$(echo "$TEST_DATA" | nc -N $SERVER_IP $SERVER_PORT)
    nc_result=$?
    if [ $nc_result -ne 0 ] ; then
      echo "test nc command failed. code=$nc_result"
      return 1
    fi
  else
    echo "server might not start listening. please check process=$pid"
  fi

  wait $pid
  result=$?

  case $result in
    0)
      if [ ! "$reply" = "$EXPECTED" ] ; then
        echo "reply is not expected. expected=$EXPECTED, got=$reply"
        result=1
      fi
      ;;
    2) echo "socket creation failed" ;;
    3) echo "address binding failed" ;;
    4) echo "socket listening failed" ;;
    5) echo "socket accepting failed" ;;
    6) echo "data receiving failed" ;;
    7) echo "data sending failed" ;;
    98) echo "socket closing failed" ;;
    99) echo "common error" ;;
    *) echo "unknown error" ;;
  esac

  return $result
}

test_http_request() {
  local test_bin="$TEST_BUILD_DIR/test.out"
  cmd="gcc -I./src -x c -o $test_bin -"

  test_valid_request_line() {
    $cmd <<'EOF'
#include "http_request.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  if ((req = create_http_request()) == NULL) {
    fprintf(stderr, "create_http_request() failed\n");
    exit(1);
  }

  if ((result = http_request_read_request(req, stdin)) != 0) {
    fprintf(stderr, "http_request_read_request() failed\n");
    exit(result);
  }

  assert(strcmp("GET", req->request_line.method) == 0);
  assert(strcmp("/test", req->request_line.uri) == 0);
  assert(strcmp("1.0", req->request_line.http_version) == 0);

  exit(0);
}
EOF
    $test_bin <<'EOF'
GET /test HTTP/1.0
EOF
    result=$?
    echo -n 'test_valid_request_line '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_invalid_request_line() {
    $cmd <<'EOF'
#include "http_request.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  if ((req = create_http_request()) == NULL) {
    fprintf(stderr, "create_http_request() failed\n");
    exit(1);
  }

  if ((result = http_request_read_request(req, stdin)) != 0) {
    fprintf(stderr, "http_request_read_request() failed\n");
  }

  assert(result == 405);
}
EOF
    $test_bin <<'EOF'
ABCDEFGHIJKLMNOPQRSTUVWXYZ
EOF
    result=$?
    echo -n 'test_invalid_request_line '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_only_method_is_invalid() {

    $cmd <<'EOF'
#include "http_request.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  if ((req = create_http_request()) == NULL) {
    fprintf(stderr, "create_http_request() failed\n");
    exit(1);
  }

  if ((result = http_request_read_request(req, stdin)) != 0) {
    fprintf(stderr, "http_request_read_request() failed\n");
  }

  assert(result == 405);
}
EOF
    $test_bin <<'EOF'
GET
EOF
    result=$?
    echo -n 'test_only_method_is_invalid '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_undefined_method_is_invalid() {

    $cmd <<'EOF'
#include "http_request.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  if ((req = create_http_request()) == NULL) {
    fprintf(stderr, "create_http_request() failed\n");
    exit(1);
  }

  if ((result = http_request_read_request(req, stdin)) != 0) {
    fprintf(stderr, "http_request_read_request() failed\n");
  }

  assert(result == 405);
}
EOF
    $test_bin <<'EOF'
TEST /test HTTP/1.0
EOF
    result=$?
    echo -n 'test_undefined_method_is_invalid '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  if test_valid_request_line && \
    test_invalid_request_line && \
    test_only_method_is_invalid && \
    test_undefined_method_is_invalid ; then
    return 0
  else
    echo 'test_http_request failed'
    return 1
  fi
}

test_string() {
  local test_bin="$TEST_BUILD_DIR/test.out"
  cmd="gcc -I./src -x c -o $test_bin -"

  test_create_string_from_valid_buffer() {
    $cmd <<'EOF'
#include "string_ext.c"
#include <assert.h>

int main()
{
  String *str;
  char *buf = "abcdefg";

  if ((str = create_string_from_buf(buf, strlen(buf))) == NULL) {
    fprintf(stderr, "create_string_from_buf() failed\n");
    exit(1);
  }

  assert(strcmp(str->buf, buf) == 0);
  assert(str->bufSize == strlen(buf)+1);
  assert(strlen(buf) == string_length(str));
  assert(string_last_char(str) == buf[strlen(buf)-1]);
}
EOF
    $test_bin
    result=$?
    echo -n 'test_create_string_from_valid_buffer '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_create_string_from_invalid_buffer() {
    $cmd <<'EOF'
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
    $test_bin
    result=$?
    echo -n 'test_create_string_from_invalid_buffer '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_empty_char_sequence() {
    $cmd <<'EOF'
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
    $test_bin
    result=$?
    echo -n 'test_empty_char_sequence '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  echo 'test_string '
  if test_create_string_from_valid_buffer && \
    test_create_string_from_invalid_buffer &&
    test_empty_char_sequence ; then
    echo 'success'
    return 0
  else
    echo 'failed'
    return 1
  fi
}

test_string_tokenizer() {
  local test_bin="$TEST_BUILD_DIR/test.out"
  cmd="gcc -I./src -x c -o $test_bin -"

  test_create_string_tokenizer() {
    $cmd <<'EOF'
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
    .len = len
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
    $test_bin
    result=$?
    echo -n 'test_create_string_tokenizer '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_empty_string() {
    $cmd <<'EOF'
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
    .len = len
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(string_tokenizer_has_next(t) == false);

}
EOF
    $test_bin
    result=$?
    echo -n 'test_empty_string '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_tokenizable_string() {
    $cmd <<'EOF'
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
    .len = len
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
    $test_bin
    result=$?
    echo -n 'test_tokenizable_string '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_delimiter_sequence() {
    $cmd <<'EOF'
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
    .len = len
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

}
EOF
    $test_bin
    result=$?
    echo -n 'test_delimiter_sequence '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_start_at_delimiter() {
    $cmd <<'EOF'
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
    .len = len
  };

  if ((t = create_string_tokenizer(s, ',')) == NULL) {
    fprintf(stderr, "create_string_tokenizer() failed\n");
    exit(1);
  }

  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "") == 0);
  assert(string_tokenizer_has_next(t) == true);
  assert(strcmp(string_tokenizer_next(t)->buf, "abc") == 0);

}
EOF
    $test_bin
    result=$?
    echo -n 'test_start_at_delimiter '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_only_one_delimiter() {
    $cmd <<'EOF'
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
    .len = len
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
    $test_bin
    result=$?
    echo -n 'test_only_one_delimiter '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_only_delimiter_sequence() {
    $cmd <<'EOF'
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
    .len = len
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
    $test_bin
    result=$?
    echo -n 'test_only_delimiter_sequence '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_char_in_delimiters() {
    $cmd <<'EOF'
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
    .len = len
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
    $test_bin
    result=$?
    echo -n 'test_char_in_delimiters '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  echo 'test_string_tokenizer '
  if test_create_string_tokenizer \
    && test_empty_string \
    && test_tokenizable_string \
    && test_delimiter_sequence \
    && test_start_at_delimiter \
    && test_only_one_delimiter \
    && test_only_delimiter_sequence \
    && test_char_in_delimiters; then
    echo 'success'
    return 0
  else
    echo 'failed'
    return 1
  fi
}

test_get_line_stored_null_byte() {
  local test_bin="$TEST_BUILD_DIR/test.out"
  cmd="gcc -I./src -x c -o $test_bin -"

  test_valid_line() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == BUFSIZE - 1);
  assert(!next_is_lf);
  assert(strcmp(buf, "ABC\n") == 0);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    $test_bin <<EOF
ABC
EOF
    result=$?
    echo -n 'test_valid_line '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_only_lf() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == 1);
  assert(!next_is_lf);
  assert(strcmp(buf, "\n") == 0);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  
  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    $test_bin <<EOF

EOF
    result=$?
    echo -n 'test_only_lf '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_empty_input() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    $test_bin <<EOF
EOF
    result=$?
    echo -n 'test_empty_input '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_next_is_lf() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == BUFSIZE-1);
  assert(strcmp(buf, "ABCD") == 0);
  assert(next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == 1);
  assert(strcmp(buf, "\n") == 0);
  assert(&next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    $test_bin <<EOF
ABCD
EOF
    result=$?
    echo -n 'test_next_is_lf '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_multi_line() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 30

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == 8);
  assert(strcmp(buf, "ABCDEFG\n") == 0);
  assert(!next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == 7);
  assert(strcmp(buf, "HIJKLM\n") == 0);
  assert(!next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == 4);
  assert(strcmp(buf, "XYZ\n") == 0);
  assert(!next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    $test_bin <<EOF
ABCDEFG
HIJKLM
XYZ
EOF
    result=$?
    echo -n 'test_multi_line '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_enough_buffer() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 4);
  assert(strcmp(buf, "ABCD") == 0);
  assert(next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 1);
  assert(strcmp(buf, "\n") == 0);
  assert(!next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 4);
  assert(strcmp(buf, "XYZ\n") == 0);
  assert(!next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    $test_bin <<EOF
ABCD
XYZ
EOF
    result=$?
    echo -n 'test_enough_buffer '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_lf_sequence() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 4);
  assert(strcmp(buf, "ABCD") == 0);
  assert(next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 1);
  assert(strcmp(buf, "\n") == 0);
  assert(next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 1);
  assert(strcmp(buf, "\n") == 0);
  assert(next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 1);
  assert(strcmp(buf, "\n") == 0);
  assert(!next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    $test_bin <<EOF
ABCD


EOF
    result=$?
    echo -n 'test_lf_sequence '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_none_lf_input() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 3);
  assert(strcmp(buf, "ABC") == 0);
  assert(!next_is_lf);

  len = get_line_stored_null_byte(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == -1);
  assert(!next_is_lf);
}
EOF
    printf 'ABC' | $test_bin
    result=$?
    echo -n 'test_none_lf_input '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  echo 'test_get_line_stored_null_byte '
  if test_valid_line && \
    test_only_lf &&
    test_empty_input &&
    test_next_is_lf &&
    test_multi_line &&
    test_enough_buffer &&
    test_lf_sequence &&
    test_none_lf_input; then
    echo 'success'
    return 0
  else
    echo 'failed'
    return 1
  fi
}

test_get_line_exclude_lf() {
  local test_bin="$TEST_BUILD_DIR/test.out"
  cmd="gcc -I./src -x c -o $test_bin -"

  test_valid_line() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 10

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);

  assert(len == 5);
  assert(strcmp(buf, "ABCDE") == 0);
}
EOF
    $test_bin << 'EOF'
ABCDE
EOF
    result=$?
    echo -n 'test_valid_line '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_next_is_lf() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 6

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 5);
  assert(next_is_lf);
  assert(strcmp(buf, "ABCDE") == 0);

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 0);
  assert(!next_is_lf);
}
EOF
    $test_bin << 'EOF'
ABCDE
EOF
    result=$?
    echo -n 'test_next_is_lf '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_just_bufsize() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 7

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 5);
  assert(!next_is_lf);
  assert(strcmp(buf, "ABCDE") == 0);

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 0);
  assert(!next_is_lf);
}
EOF
    $test_bin << 'EOF'
ABCDE
EOF
    result=$?
    echo -n 'test_just_bufsize '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_over_than_bufsize() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 5

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == -1);
}
EOF
    $test_bin << 'EOF'
ABCDE
EOF
    result=$?
    echo -n 'test_over_than_bufsize '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }


  test_multi_line() {
    $cmd <<'EOF'
#include "io.c"
#include <assert.h>

#define BUFSIZE 6

int main()
{
  char buf[BUFSIZE];
  bool next_is_lf;
  ssize_t len;

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 5);
  assert(next_is_lf);
  assert(strcmp(buf, "ABCDE") == 0);

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 0);
  assert(!next_is_lf);

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 3);
  assert(next_is_lf);
  assert(strcmp(buf, "DEF") == 0);

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 0);
  assert(!next_is_lf);

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == 4);
  assert(!next_is_lf);
  assert(strcmp(buf, "HIJK") == 0);

  len = get_line_excluded_lf(stdin, buf, BUFSIZE, &next_is_lf);
  assert(len == -1);
}
EOF
    $test_bin << 'EOF'
ABCDE
DEF

HIJK
EOF
    result=$?
    echo -n 'test_multi_line '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  echo 'test_get_line_exclude_lf '
  if test_valid_line && \
    test_next_is_lf && \
    test_just_bufsize && \
    test_over_than_bufsize && \
    test_multi_line ; then
    echo 'success'
    return 0
  else
    echo 'failed'
    return 1
  fi
}

test_http_request_read_request() {
  local test_bin="$TEST_BUILD_DIR/test.out"
  cmd="gcc -I./src -x c -o $test_bin -"

  test_valid_http_request_line() {

    $cmd <<'EOF'
#include "http_request.c"
#include "io.c"
#include "string_ext.c"
#include "string_tokenizer.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  req = create_http_request();
  assert(req != NULL);

  result = http_request_read_request(req, stdin);

  assert(result == 0);
  assert(string_compare_str(req->request_line.method, "GET") == 0);
  assert(string_compare_str(req->request_line.uri, "/test") == 0);
  assert(string_compare_str(req->request_line.http_version, "1.0") == 0);
}
EOF
    $test_bin <<'EOF'
GET /test HTTP/1.0
EOF
    result=$?
    echo -n 'test_valid_http_request_line '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_invalid_method() {

    $cmd <<'EOF'
#include "http_request.c"
#include "io.c"
#include "string_ext.c"
#include "string_tokenizer.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  req = create_http_request();
  assert(req != NULL);

  result = http_request_read_request(req, stdin);

  assert(result == HTTP_STATUS_405_METHOD_NOT_ALLOWED);
}
EOF
    $test_bin <<'EOF'
INVALID /test HTTP/1.0
EOF
    result=$?
    echo -n 'test_invalid_method '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_only_method() {

    $cmd <<'EOF'
#include "http_request.c"
#include "io.c"
#include "string_ext.c"
#include "string_tokenizer.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  req = create_http_request();
  assert(req != NULL);

  result = http_request_read_request(req, stdin);

  assert(result == HTTP_STATUS_400_BAD_REQUEST);
}
EOF
    $test_bin <<'EOF'
GET
EOF
    result=$?
    echo -n 'test_only_method '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_version_is_not_exist() {

    $cmd <<'EOF'
#include "http_request.c"
#include "io.c"
#include "string_ext.c"
#include "string_tokenizer.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  req = create_http_request();
  assert(req != NULL);

  result = http_request_read_request(req, stdin);

  assert(result == HTTP_STATUS_400_BAD_REQUEST);
}
EOF
    $test_bin <<'EOF'
GET /test
EOF
    result=$?
    echo -n 'test_version_is_not_exist '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  test_extra_token_string() {

    $cmd <<'EOF'
#include "http_request.c"
#include "io.c"
#include "string_ext.c"
#include "string_tokenizer.c"
#include <assert.h>

int main()
{
  HttpRequest *req;
  int result;

  req = create_http_request();
  assert(req != NULL);

  result = http_request_read_request(req, stdin);

  assert(result == HTTP_STATUS_400_BAD_REQUEST);
}
EOF
    $test_bin <<'EOF'
GET /test HTTP/1.0 abcdefg
EOF
    result=$?
    echo -n 'test_extra_token_string '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  if test_valid_http_request_line && \
    test_invalid_method && \
    test_only_method && \
    test_version_is_not_exist && \
    test_extra_token_string; then
    return 0
  else
    echo 'test_http_request_read_request failed'
    return 1
  fi
}

main() {
  mkdir -p "$TEST_BUILD_DIR"

  if test_string && \
    test_string_tokenizer && \
    test_get_line_stored_null_byte && \
    test_get_line_exclude_lf ; then
    # test_http_request_read_request; then
    echo "test OK!"
  else
    echo "test NG!"
  fi
}

main
