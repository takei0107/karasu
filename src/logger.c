#include "logger.h"

static Logger *app_logger = NULL;

static Logger *alloc_logger();
static Logger *create_logger();

karasu_result_int init_app_logger(LogType log_type, FILE *fp)
{
    switch (log_type) {
        case LOG_STDOUT:
            app_logger = create_stdout_logger();
            if (app_logger == NULL)
                fprintf(stderr, "create_stdout_logger() failed\n");
            break;
        case LOG_STDERR:
            app_logger = create_stderr_logger();
            if (app_logger == NULL)
                fprintf(stderr, "create_stderr_logger() failed\n");
            break;
        case LOG_FILE:
            app_logger = create_logger(log_type, fp);
            if (app_logger == NULL)
                fprintf(stderr, "create_logger() failed\n");
            break;
        default:
            app_logger = NULL;
            fprintf(stderr, "unexpected log-type\n");
            break;
    }

    return app_logger == NULL ? KARASU_NG : KARASU_OK;
}

void app_log_fmt(const char *fmt, ...)
{
    va_list args;
    va_start(args, fmt);
    vfprintf(app_logger->log_stream, fmt, args);
    va_end(args);
}

void app_perror(const char *s)
{
    logger_perror(app_logger, s);
}

static Logger *alloc_logger()
{
    Logger *logger;
    char *err;

    if ((logger = (Logger*)malloc(sizeof(Logger))) == NULL) {
        err = strerror(errno);
        app_log_fmt("malloc(3): ");
        app_log_fmt(err);
        app_log_fmt("\n");
        return NULL;
    }

    return logger;
}

static Logger *create_logger(LogType log_type, FILE *stream)
{
    Logger *logger;

    if ((logger = alloc_logger()) == NULL) {
        app_log_fmt("alloc_logger() failed\n");
        return NULL;
    }

    logger->log_type = log_type;
    logger->log_stream = stream;

    return logger;
}

Logger *create_stdout_logger()
{
    Logger *logger;

    if ((logger = create_logger(LOG_STDOUT, stdout)) == NULL) {
        app_log_fmt("create_logger() failed\n");
        return NULL;
    }

    return logger;
}

Logger *create_stderr_logger()
{
    Logger *logger;

    if ((logger = create_logger(LOG_STDERR, stderr)) == NULL) {
        app_log_fmt("create_logger() failed\n");
        return NULL;
    }

    return logger;
}

Logger *create_file_logger(FILE *fp)
{
    Logger *logger;

    if ((logger = create_logger(LOG_FILE, fp)) == NULL) {
        app_log_fmt("create_logger() failed\n");
        return NULL;
    }

    return logger;
}

void logger_log_fmt(Logger *logger, const char *fmt, ...)
{
    va_list args;
    va_start(args, fmt);
    vfprintf(logger->log_stream, fmt, args);
    va_end(args);
}

void logger_perror(Logger *logger, const char *s)
{
    char *err = strerror(errno);
    logger_log_fmt(logger, s);
    logger_log_fmt(logger, ": ");
    logger_log_fmt(logger, err);
    logger_log_fmt(logger, "\n");
}

