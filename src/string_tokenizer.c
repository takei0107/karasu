#include "./string_tokenizer.h"

StringTokenizer *create_string_tokenizer(const String *s, char delimiter)
{
    StringTokenizer *t;

    if (s == NULL) {
        fprintf(stderr, "args:s is NULL\n");
        return NULL;
    }

    if ((t = (StringTokenizer *)malloc(sizeof(StringTokenizer))) == NULL) {
        perror("malloc(3)");
        return NULL;
    }

    t->s = s;
    t->delimiter = delimiter;
    t->p = string_to_str(s);
    t->endWithDelimiter = (string_last_char(s) == delimiter) ? true : false;
    t->finished = false;

    return t;
}

void free_string_tokenizer(StringTokenizer *tok)
{
    if (tok == NULL) {
        fprintf(stderr, "args:tok is NULL\n");
        return;
    }

    free(tok);
}

String *string_tokenizer_next(StringTokenizer *t)
{
    char cs[2], *p;
    size_t len;
    String *token;

    if (!string_tokenizer_has_next(t)) {
        return NULL;
    }

    if (*t->p == '\0') {
        t->finished = true;
        if (t->endWithDelimiter) {
            p = "";
            len = 0;
        } else {
            return NULL;
        }
    } else {
        cs[0] = t->delimiter;
        cs[1] = '\0';
        p = t->p;
        len = strcspn(p, cs);
        t->p += len + 1;

        if (t->p >= (t->s->buf + t->s->len) && !t->endWithDelimiter) {
            t->finished = true;
        }
    }

    if ((token = create_string_from_buf(p, len)) == NULL) {
        fprintf(stderr, "create_string_from_buf() failed\n");
        return NULL;
    }

    return token;
}

bool string_tokenizer_has_next(StringTokenizer *t)
{
    if (t == NULL) {
        return false;
    }

    if (t->finished) {
        return false;
    }

    if (*t->p == '\0') {
        return t->endWithDelimiter;
    }

    return true;
}
