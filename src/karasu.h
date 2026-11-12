#ifndef KARASU_H
#define KARASU_H

#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>

#include <string.h>

#include <unistd.h>

#define KARASU_OK 0
#define KARASU_IS_SUCCESS(expr) (((expr) == KARASU_OK) ? 1 : 0)
#define KARASU_IS_FAILE(expr) (!KARASU_IS_SUCCESS(expr))

#endif
