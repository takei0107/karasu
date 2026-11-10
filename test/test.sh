#!/bin/bash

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
  gcc -I./src -x c -o "$test_bin" - <<'EOF'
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

  return 0;
}
EOF
  $test_bin <<'EOF'
GET /test HTTP/1.0

EOF
}

main() {
  mkdir -p "$TEST_BUILD_DIR"

  if test_http_request && test_server ; then
    echo "test OK!"
  else
    echo "test NG!"
  fi
}

main
