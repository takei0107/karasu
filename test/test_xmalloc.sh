#!/bin/bash

source test/common/common.sh

test_xmalloc() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "xmalloc.c"
#include <assert.h>

int main()
{
  XmallocResult result = xmalloc(1);
  assert(result.internal.reason == Success);
  assert(result.internal.system_errno == 0);
  assert(result.ptr != NULL);
}
EOF

  exec_test_bin
}

test_xmalloc_failed() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "xmalloc.c"
#include <assert.h>

int main()
{
  XmallocResult result = xmalloc(SIZE_MAX);
  assert(result.internal.reason == ErrorMallocFailed);
  assert(result.internal.system_errno == ENOMEM);
  assert(result.ptr == NULL);
}
EOF

  exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_xmalloc \
  test_xmalloc_failed
