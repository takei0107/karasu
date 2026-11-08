CC = gcc
CFLAGS = -Wall

SRCS_DIR = ./src
BUILD_DIR = ./build

SRCS = $(wildcard $(SRCS_DIR)/*.c)
OBJS = $(SRCS:$(SRCS_DIR)/%.c=$(BUILD_DIR)/%.o)
TARGET = $(BUILD_DIR)/karasu

.PHONY: test

$(TARGET): $(OBJS)
	$(CC) -o $@ $^

$(BUILD_DIR)/%.o: $(SRCS_DIR)/%.c
	mkdir -p $(BUILD_DIR)
	$(CC) $(CFLAGS) -c -o $@ $<

test: $(TARGET)
	bash ./test/test.sh
