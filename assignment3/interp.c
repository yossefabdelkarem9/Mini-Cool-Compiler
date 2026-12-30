/* The interpreter: runs the program by walking the syntax tree. */
#include <math.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "node.h"

/* A value is a number or a string. */
typedef struct {
    int is_string;
    double num;
    char *str;
} Value;

/* ---------- the single symbol table ---------- */
typedef struct {
    const char *name;
    Value value;
} Symbol;

static Symbol *table = NULL;
static int count = 0, capacity = 0;

static Symbol *find(const char *name)
{
    int i;
    for (i = 0; i < count; i++)
        if (strcmp(table[i].name, name) == 0) return &table[i];
    return NULL;
}

static void runtime_error(const Node *n, const char *format, ...)
{
    va_list args;
    printf("#%d runtime error: ", n->line);
    va_start(args, format);
    vprintf(format, args);
    va_end(args);
    printf("\n");
    exit(1);
}

static void *check_memory(void *p)
{
    if (p == NULL) { fprintf(stderr, "out of memory\n"); exit(2); }
    return p;
}

static void add_symbol(const char *name, Value v)
{
    if (count == capacity) {
        capacity = capacity ? capacity * 2 : 16;
        table = check_memory(realloc(table, capacity * sizeof(Symbol)));
    }
    table[count].name = name;
    table[count].value = v;
    count++;
}

static Value number(double x)
{
    Value v;
    v.is_string = 0;
    v.num = x;
    v.str = NULL;
    return v;
}

static Value string(char *s)
{
    Value v;
    v.is_string = 1;
    v.num = 0;
    v.str = s;
    return v;
}

/* ---------- expressions ---------- */
static Value eval(const Node *n);

static Value eval_op(const Node *n)
{
    Value left = eval(n->a);
    Value right = eval(n->b);
    const char *op = n->text;
    double x, y;

    /* + also joins two strings */
    if (strcmp(op, "+") == 0 && left.is_string && right.is_string) {
        char *s = check_memory(malloc(strlen(left.str) + strlen(right.str) + 1));
        strcpy(s, left.str);
        strcat(s, right.str);
        return string(s);
    }

    if (left.is_string || right.is_string)
        runtime_error(n, "bad operands for %s", op);

    x = left.num;
    y = right.num;
    if (strcmp(op, "+") == 0) return number(x + y);
    if (strcmp(op, "-") == 0) return number(x - y);
    if (strcmp(op, "*") == 0) return number(x * y);
    if (strcmp(op, "/") == 0 || strcmp(op, "%") == 0) {
        if (y == 0) runtime_error(n, "division by zero");
        return number(op[0] == '/' ? x / y : fmod(x, y));
    }
    if (strcmp(op, "<") == 0)  return number(x < y);
    if (strcmp(op, "<=") == 0) return number(x <= y);
    if (strcmp(op, ">") == 0)  return number(x > y);
    if (strcmp(op, ">=") == 0) return number(x >= y);
    if (strcmp(op, "==") == 0) return number(x == y);
    return number(x != y);
}

static Value eval(const Node *n)
{
    Symbol *s;
    Value v;

    switch (n->kind) {
    case N_NUM:
    case N_BOOL:
        return number(n->num);
    case N_STR:
        return string(n->text);
    case N_ID:
        s = find(n->text);
        if (s == NULL) runtime_error(n, "undeclared variable %s", n->text);
        return s->value;
    case N_NEG:
        v = eval(n->a);
        if (v.is_string) runtime_error(n, "bad operands for -");
        return number(-v.num);
    case N_OP:
        return eval_op(n);
    default:
        return number(0);       /* statements are never evaluated */
    }
}

/* ---------- statements ---------- */
static int is_true(const Node *statement, const Node *condition)
{
    Value v = eval(condition);
    if (v.is_string) runtime_error(statement, "condition is not a number");
    return v.num != 0;
}

static void exec(const Node *n)
{
    Symbol *s;
    Value v;

    switch (n->kind) {
    case N_VAR:
        v = n->a ? eval(n->a) : number(0);
        if (find(n->text)) runtime_error(n, "already declared %s", n->text);
        add_symbol(n->text, v);
        break;
    case N_ASSIGN:
        v = eval(n->a);
        s = find(n->text);
        if (s == NULL) runtime_error(n, "undeclared variable %s", n->text);
        s->value = v;
        break;
    case N_PRINT:
        v = eval(n->a);
        if (v.is_string) printf("%s\n", v.str);
        else printf("%g\n", v.num);
        break;
    case N_BLOCK:
        exec_list(n->a);
        break;
    case N_IF:
        if (is_true(n, n->a)) exec_list(n->b);
        else exec_list(n->c);
        break;
    case N_FOR:
        for (exec(n->a); is_true(n, n->b); exec(n->c))
            exec_list(n->d);
        break;
    default:
        break;
    }
}

void exec_list(const Node *n)
{
    for (; n != NULL; n = n->next)
        exec(n);
}
