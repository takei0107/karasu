#!/bin/bash

BUILD_DIR=./build
BIN=$BUILD_DIR/karasu

SERVER_IP=127.0.0.1
SERVER_PORT=8080

test_server() {
  TEST_DATA="Test Data"
  EXPECTED="karasu"

  $BIN &
  pid=$!

  reply=$(echo "$TEST_DATA" | nc -N $SERVER_IP $SERVER_PORT)
  if [ $? -ne 0 ] ; then
    echo "test nc command failed"
    return 1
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
