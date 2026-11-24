#ifndef LOGGER_H
#define LOGGER_H

#include "karasu.h"

enum log_type {
    LOG_STDOUT,
    LOG_STDERR,
    LOG_FILE
};
typedef enum log_type LogType;

struct logger_t {
    LogType log_type;
    FILE *log_stream;
};
typedef struct logger_t Logger;

karasu_result_int init_app_logger(LogType log_type, FILE *fp);

Logger *create_stdout_logger();
Logger *create_stderr_logger();
Logger *create_file_logger(FILE *fp);

void app_log_fmt(const char *fmt, ...);
void app_perror(const char *s);

void logger_log_fmt(Logger *logger, const char *fmt, ...);
void logger_perror(Logger *logger, const char *s);

#endif
