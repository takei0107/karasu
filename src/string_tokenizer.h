#ifndef STRING_TOKENIZER_H
#define STRING_TOKENIZER_H

#include "./string_ext.h"

struct string_tokenizer_t {
    const String *s;
    char delimiter;
    char *p;
    bool endWithDelimiter;
    bool finished;
};
typedef struct string_tokenizer_t StringTokenizer;

StringTokenizer *create_string_tokenizer(const String *s, char delimiter);
void free_string_tokenizer(StringTokenizer *tok);

String *string_tokenizer_next(StringTokenizer *t);
bool string_tokenizer_has_next(StringTokenizer *t);

#endif
