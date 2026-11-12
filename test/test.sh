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
    fprintf(stderr, "create_string_from_buf()\n");
    exit(1);
  }

  assert(strcmp(str->buf, buf) == 0);
  assert(str->bufSize == strlen(buf)+1);
  assert(strlen(buf) == string_length(str));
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
    echo -n 'test_create_string_from_valid_buffer '
    if [ $result -eq 0 ] ; then
      echo 'PASS'
      return 0
    else
      echo 'NG'
      return 1
    fi
  }

  if test_create_string_from_valid_buffer && \
    test_create_string_from_invalid_buffer; then
    return 0
  else
    echo 'test_string failed'
    return 1
  fi
}

main() {
  mkdir -p "$TEST_BUILD_DIR"

  if test_string && test_http_request && test_server ; then
    echo "test OK!"
  else
    echo "test NG!"
  fi
}

main
