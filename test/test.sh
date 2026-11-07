#!/bin/bash

test_print_karasu() {
  out=$(./build/karasu)
  if [ ! "$out" = "karasu" ]; then
    echo "output is not \"karasu\""
    return 1
  fi
}

main() {
  if test_print_karasu ; then
    echo "test OK!"
  else
    echo "test NG!"
  fi
}

main
