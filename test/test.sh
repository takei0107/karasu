#!/bin/bash

BUILD_DIR=./build
BIN=$BUILD_DIR/karasu

test_prepare_socket() {
  $BIN
  result=$?

  case $result in
    0) ;;
    2) echo "socket creation failed" ;;
    3) echo "address binding failed" ;;
    4) echo "socket listening failed" ;;
    99) echo "socket closing failed" ;;
    *) echo "unknown error"
  esac

  return $result
}

main() {
  if test_prepare_socket ; then
    echo "test OK!"
  else
    echo "test NG!"
  fi
}

main
