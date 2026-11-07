CC = gcc
CFLAGS = -Wall

SRC_DIR = src
BUILD_DIR = build

SRCS = $(SRC_DIR)/karasu.c
OBJS = $(BUILD_DIR)/karasu.o
TARGET = $(BUILD_DIR)/karasu

.PHONY: test

$(TARGET): $(OBJS)
	$(CC) -o $@ $^

$(OBJS): $(SRCS)
	$(CC) $(CFLAGS) -c -o $@ $^

test: $(TARGET)
	bash ./test/test.sh
