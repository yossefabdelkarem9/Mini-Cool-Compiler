/* The syntax tree shared by the parser, the tree printer and the interpreter. */
#ifndef NODE_H
#define NODE_H

typedef enum {
    N_NUM, N_STR, N_BOOL, N_ID, N_OP, N_NEG,
    N_VAR, N_ASSIGN, N_PRINT, N_BLOCK, N_IF, N_FOR
} Kind;

/* Children by kind:
     N_OP     a = left,  b = right
     N_NEG    a = expression
     N_VAR    a = value (may be NULL)
     N_ASSIGN a = value
     N_PRINT  a = value
     N_BLOCK  a = statements
     N_IF     a = condition, b = then part, c = else part; num = has else
     N_FOR    a = init, b = condition, c = step, d = body                 */
typedef struct Node {
    Kind kind;
    int line;                   /* curr_lineno when the node was built */
    double num;                 /* N_NUM, N_BOOL, N_IF */
    char *text;                 /* name, string or operator */
    struct Node *a, *b, *c, *d;
    struct Node *next;          /* next statement in a list */
} Node;

Node *new_node(Kind kind, char *text, Node *a, Node *b, Node *c, Node *d);
void print_tree(const Node *n, int depth);
void exec_list(const Node *n);

#endif
