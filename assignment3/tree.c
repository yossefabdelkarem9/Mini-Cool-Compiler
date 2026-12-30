/* Building and printing the syntax tree. */
#include <stdio.h>
#include <stdlib.h>
#include "node.h"

extern int curr_lineno;

Node *new_node(Kind kind, char *text, Node *a, Node *b, Node *c, Node *d)
{
    Node *n = calloc(1, sizeof(Node));
    if (n == NULL) { fprintf(stderr, "out of memory\n"); exit(2); }
    n->kind = kind;
    n->line = curr_lineno;
    n->text = text;
    n->a = a; n->b = b; n->c = c; n->d = d;
    return n;
}

static void indent(int depth)
{
    int i;
    for (i = 0; i < depth; i++) printf("  ");
}

/* A heading such as COND, with its part one level deeper. */
static void print_part(const char *title, const Node *part, int depth)
{
    indent(depth);
    printf("%s\n", title);
    print_tree(part, depth + 1);
}

/* Print a string node; newlines are escaped to keep one node per line. */
static void print_str(const char *s)
{
    printf("STR \"");
    for (; *s; s++) {
        if (*s == '\n') printf("\\n");
        else if (*s == '\t') printf("\\t");
        else if (*s == '"') printf("\\\"");
        else if (*s == '\\') printf("\\\\");
        else putchar(*s);
    }
    printf("\"\n");
}

/* Prints a node and all the nodes linked after it. */
void print_tree(const Node *n, int depth)
{
    for (; n != NULL; n = n->next) {
        indent(depth);
        switch (n->kind) {
        case N_NUM:  printf("NUM %g\n", n->num); break;
        case N_STR:  print_str(n->text); break;
        case N_BOOL: printf("BOOL %s\n", n->num ? "true" : "false"); break;
        case N_ID:   printf("ID %s\n", n->text); break;
        case N_OP:
            printf("OP %s\n", n->text);
            print_tree(n->a, depth + 1);
            print_tree(n->b, depth + 1);
            break;
        case N_NEG:
            printf("NEG\n");
            print_tree(n->a, depth + 1);
            break;
        case N_VAR:
            printf("VAR %s\n", n->text);
            print_tree(n->a, depth + 1);
            break;
        case N_ASSIGN:
            printf("ASSIGN %s\n", n->text);
            print_tree(n->a, depth + 1);
            break;
        case N_PRINT:
            printf("PRINT\n");
            print_tree(n->a, depth + 1);
            break;
        case N_BLOCK:
            printf("BLOCK\n");
            print_tree(n->a, depth + 1);
            break;
        case N_IF:
            printf("IF\n");
            print_part("COND", n->a, depth + 1);
            print_part("THEN", n->b, depth + 1);
            if (n->num) print_part("ELSE", n->c, depth + 1);
            break;
        case N_FOR:
            printf("FOR\n");
            print_part("INIT", n->a, depth + 1);
            print_part("COND", n->b, depth + 1);
            print_part("STEP", n->c, depth + 1);
            print_part("BODY", n->d, depth + 1);
            break;
        }
    }
}
