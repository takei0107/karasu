#!/bin/bash

BUILD_DIR=./build
BIN=$BUILD_DIR/karasu

test_socket_created_successfully() {
  if ! $BIN ; then
    echo "socket creation failed"
    return 1
  fi
}

main() {
  if test_socket_created_successfully ; then
    echo "test OK!"
  else
    echo "test NG!"
  fi
}

main
