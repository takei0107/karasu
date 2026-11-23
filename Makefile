CC = gcc
CFLAGS = -Wall -Isrc -Isrc/http -Isrc/server

SRCS_DIR = ./src
BUILD_DIR = ./build

SRCS = $(wildcard $(SRCS_DIR)/*.c)
OBJS = $(SRCS:$(SRCS_DIR)/%.c=$(BUILD_DIR)/%.o)
TARGET = $(BUILD_DIR)/karasu

TEST_DIR = ./test
TEST_SCRIPTS = $(wildcard $(TEST_DIR)/test_*.sh)

.PHONY: test

$(TARGET): $(OBJS)
	$(CC) -o $@ $^

$(BUILD_DIR)/%.o: $(SRCS_DIR)/%.c
	mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -c -o $@ $<

test: $(TEST_SCRIPTS)
	@for test_script in $^; do \
		set -e; \
		bash $$test_script; \
	done
