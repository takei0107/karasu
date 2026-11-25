#!/bin/bash

source test/common/common.sh

test_xmalloc() {
  $TEST_BIN_BUILD_CMD_FROM_STDIN <<'EOF'
#include "xmalloc.c"
#include <assert.h>

int main()
{
  PtrResult presult = xmalloc(1);
  assert(presult.inner.reason == NONE);
  assert(presult.inner.system_errno == 0);
  assert(presult.ptr != NULL);
  assert(RESULT_IS_SUCCESS(presult.inner));

  char *p = presult.ptr;
  *p = 'x';
  assert(*(char *)presult.ptr == 'x');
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
  PtrResult presult = xmalloc(SIZE_MAX);
  assert(presult.inner.reason == ERROR_MALLOC_FAILED);
  assert(presult.inner.system_errno == ENOMEM);
  assert(presult.ptr == NULL);
  assert(!RESULT_IS_SUCCESS(presult.inner));
}
EOF

  exec_test_bin
}

run_test_scripts ${BASH_SOURCE[0]} \
  test_xmalloc \
  test_xmalloc_failed
