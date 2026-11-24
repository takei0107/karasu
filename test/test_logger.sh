#!/bin/bash

source test/common/common.sh

test_create_logger() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  LogType lt = LOG_STDOUT;
  FILE *f = stdout;
  Logger *logger = create_logger(lt, f);
  assert(logger != NULL);
  assert(logger->log_type == lt);
  assert(logger->log_stream == f);
}
EOF

  exec_test_bin
}

test_create_stdout_logger() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  Logger *logger = create_stdout_logger();
  assert(logger != NULL);
  assert(logger->log_type == LOG_STDOUT);
  assert(logger->log_stream == stdout);
}
EOF

  exec_test_bin
}

test_create_stderr_logger() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  Logger *logger = create_stderr_logger();
  assert(logger != NULL);
  assert(logger->log_type == LOG_STDERR);
  assert(logger->log_stream == stderr);
}
EOF

  exec_test_bin
}

test_create_file_logger() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  Logger *logger = create_file_logger(NULL);
  assert(logger != NULL);
  assert(logger->log_type == LOG_FILE);
  assert(logger->log_stream == NULL);
}
EOF

  exec_test_bin
}

test_init_app_logger() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  LogType lt = LOG_STDOUT;
  FILE *f = stdout;
  assert(app_logger == NULL);
  assert(init_app_logger(lt, f) == KARASU_OK);
  assert(app_logger != NULL);
  assert(app_logger->log_type == lt);
  assert(app_logger->log_stream == f);
}
EOF

  exec_test_bin
}

test_logger_log_fmt() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  Logger *logger = create_stdout_logger();
  assert(logger != NULL);

  logger_log_fmt(logger, "abcdefg\n");
}
EOF

  expected=$(printf "abcdefg\n")
  got=$(exec_test_bin)
  if [ "$got" != "$expected" ]; then
    echo "expected=$expected, but got=$got" 1>&2
    return 1
  fi
}

test_logger_perror() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  Logger *logger = create_stdout_logger();
  assert(logger != NULL);

  errno = EUSERS;
  logger_perror(logger, "printf(3)");
}
EOF

  expected=$(printf "printf(3): Too many users\n")
  got=$(exec_test_bin)
  if [ "$got" != "$expected" ]; then
    echo "expected=$expected, but got=$got" 1>&2
    return 1
  fi
}

test_app_log_fmt() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  assert(init_app_logger(LOG_STDOUT, stdout) == KARASU_OK);
  app_log_fmt("abcdefg\n");
}
EOF

  expected=$(printf "abcdefg\n")
  got=$(exec_test_bin)
  if [ "$got" != "$expected" ]; then
    echo "expected=$expected, but got=$got" 1>&2
    return 1
  fi
}

test_app_perror() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "logger.c"
#include <assert.h>

int main()
{
  assert(init_app_logger(LOG_STDOUT, stdout) == KARASU_OK);
  errno = EUSERS;
  app_perror("printf(3)");
}
EOF

  expected=$(printf "printf(3): Too many users\n")
  got=$(exec_test_bin)
  if [ "$got" != "$expected" ]; then
    echo "expected=$expected, but got=$got" 1>&2
    return 1
  fi
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_create_logger \
  test_create_stdout_logger \
  test_create_stderr_logger \
  test_create_file_logger \
  test_init_app_logger \
  test_logger_log_fmt \
  test_logger_perror \
  test_app_log_fmt \
  test_app_perror
