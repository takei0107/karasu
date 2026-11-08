#!/bin/bash

BUILD_DIR=./build
BIN=$BUILD_DIR/karasu

SERVER_IP=127.0.0.1
SERVER_PORT=8080

test_server() {
  $BIN &
  pid=$!

  echo "Test Data" | nc $SERVER_IP $SERVER_PORT

  wait $pid
  result=$?

  case $result in
    0) ;;
    2) echo "socket creation failed" ;;
    3) echo "address binding failed" ;;
    4) echo "socket listening failed" ;;
    5) echo "socket accepting failed" ;;
    6) echo "data receiving failed" ;;
    99) echo "socket closing failed" ;;
    *) echo "unknown error"
  esac

  return $result
}

main() {
  if test_server ; then
    echo "test OK!"
  else
    echo "test NG!"
  fi
}

main
