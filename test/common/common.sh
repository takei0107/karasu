BUILD_DIR=build
BIN=$BUILD_DIR/karasu

TEST_BUILD_DIR="test/build"
TEST_BIN="$TEST_BUILD_DIR/test.out"

TEST_BIN_BUILD_CMD_FROM_STDIN="gcc -Isrc -Isrc/http -Isrc/server -x c -o $TEST_BIN -"

clean_test_bin() {
  [ -f "$TEST_BIN" ] && rm -f "$TEST_BIN"
}

exec_test_bin() {
  if [ ! -x $TEST_BIN ]; then
    echo "test binary:$TEST_BIN is not executable or exist"
    return 1
  fi

  $TEST_BIN
  result=$?

  clean_test_bin

  return $result
}

run_test_scripts() {
  if [ $# -lt 2 ]; then
    echo 'requires no less than 2 args'
    echo 'Usage: run_test_scripts <script name> <func name[s...]>'
  fi

  local script_name=$1

  shift

  result=0
  echo "test script:$script_name start"
  for func_name in "$@"; do
    echo "[$func_name]"

    $func_name
    result=$?

    if [ $result -eq 0 ]; then
      echo 'PASS'
    else
      echo 'NG'
      break
    fi
  done

  echo -n "test script:$script_name finished. result="
  if [ $result -eq 0 ]; then
    echo 'OK'
  else
    echo 'NG'
  fi

  return $result
}
