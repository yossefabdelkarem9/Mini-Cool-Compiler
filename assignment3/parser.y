%{
/* Mini-Cool interpreter: the parser builds a syntax tree, then it is
   printed (tree.c) and run (interp.c). */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* room for long programs: stmts is right-recursive */
#define YYMAXDEPTH 1000000

extern int curr_lineno;
extern FILE *yyin;
int scan_token(void);
int yylex(void);
void yyerror(const char *msg);
%}

%code requires {
#include "node.h"
}

%code {
static int errors = 0;
static Node *root = NULL;

static Node *number_node(char *text)
{
    Node *n = new_node(N_NUM, NULL, NULL, NULL, NULL, NULL);
    n->num = atof(text);
    free(text);
    return n;
}

static Node *bool_node(int value)
{
    Node *n = new_node(N_BOOL, NULL, NULL, NULL, NULL, NULL);
    n->num = value;
    return n;
}

static Node *op_node(char *op, Node *left, Node *right)
{
    return new_node(N_OP, op, left, right, NULL, NULL);
}

static Node *if_node(Node *cond, Node *then_part, Node *else_part, int has_else)
{
    Node *n = new_node(N_IF, NULL, cond, then_part, else_part, NULL);
    n->num = has_else;
    return n;
}
}

%union {
    char *str;
    Node *node;
}

%token <str> IDENT INT FLOAT STRING ERROR
%token VAR DEF RETURN IF THEN ELSE FI WHILE LOOP POOL PRINT NOT TRUE FALSE FOR
%token PLUS MINUS TIMES DIVIDE MOD
%token ASSIGN EQ NE LT LE GT GE
%token LPAREN RPAREN LBRACE RBRACE COMMA SEMICOLON

%type <node> stmts stmt assign expr

/* lowest precedence first */
%nonassoc LT LE GT GE EQ NE
%left PLUS MINUS
%left TIMES DIVIDE MOD
%right UMINUS

%%

program
    : stmts                     { root = $1; }
    ;

stmts
    : %empty                    { $$ = NULL; }
    | stmt stmts                {
                                    /* the error rule gives NULL: skip it */
                                    if ($1) { $1->next = $2; $$ = $1; }
                                    else $$ = $2;
                                }
    ;

stmt
    : VAR IDENT SEMICOLON               { $$ = new_node(N_VAR, $2, NULL, NULL, NULL, NULL); }
    | VAR IDENT ASSIGN expr SEMICOLON   { $$ = new_node(N_VAR, $2, $4, NULL, NULL, NULL); }
    | assign SEMICOLON                  { $$ = $1; }
    | PRINT LPAREN expr RPAREN SEMICOLON
                                        { $$ = new_node(N_PRINT, NULL, $3, NULL, NULL, NULL); }
    | IF expr THEN stmts FI             { $$ = if_node($2, $4, NULL, 0); }
    | IF expr THEN stmts ELSE stmts FI  { $$ = if_node($2, $4, $6, 1); }
    | FOR assign SEMICOLON expr SEMICOLON assign LOOP stmts POOL
                                        { $$ = new_node(N_FOR, NULL, $2, $4, $6, $8); }
    | LBRACE stmts RBRACE               { $$ = new_node(N_BLOCK, NULL, $2, NULL, NULL, NULL); }
    | error SEMICOLON                   { $$ = NULL; }
    ;

assign
    : IDENT ASSIGN expr         { $$ = new_node(N_ASSIGN, $1, $3, NULL, NULL, NULL); }
    ;

expr
    : INT                       { $$ = number_node($1); }
    | FLOAT                     { $$ = number_node($1); }
    | STRING                    { $$ = new_node(N_STR, $1, NULL, NULL, NULL, NULL); }
    | IDENT                     { $$ = new_node(N_ID, $1, NULL, NULL, NULL, NULL); }
    | TRUE                      { $$ = bool_node(1); }
    | FALSE                     { $$ = bool_node(0); }
    | LPAREN expr RPAREN        { $$ = $2; }
    | expr PLUS expr            { $$ = op_node("+", $1, $3); }
    | expr MINUS expr           { $$ = op_node("-", $1, $3); }
    | expr TIMES expr           { $$ = op_node("*", $1, $3); }
    | expr DIVIDE expr          { $$ = op_node("/", $1, $3); }
    | expr MOD expr             { $$ = op_node("%", $1, $3); }
    | expr LT expr              { $$ = op_node("<", $1, $3); }
    | expr LE expr              { $$ = op_node("<=", $1, $3); }
    | expr GT expr              { $$ = op_node(">", $1, $3); }
    | expr GE expr              { $$ = op_node(">=", $1, $3); }
    | expr EQ expr              { $$ = op_node("==", $1, $3); }
    | expr NE expr              { $$ = op_node("!=", $1, $3); }
    | MINUS expr %prec UMINUS   { $$ = new_node(N_NEG, NULL, $2, NULL, NULL, NULL); }
    ;

%%

/* Lexical errors are printed and counted here and never reach the parser. */
int yylex(void)
{
    int t;
    while ((t = scan_token()) == ERROR) {
        const unsigned char *p = (const unsigned char *)yylval.str;
        printf("#%d ERROR \"", curr_lineno);
        for (; *p; p++) {
            if (*p < 32 || *p >= 127) printf("\\%03o", *p);
            else putchar(*p);
        }
        printf("\"\n");
        free(yylval.str);
        errors++;
    }
    return t;
}

void yyerror(const char *msg)
{
    (void)msg;
    printf("#%d syntax error\n", curr_lineno);
    errors++;
}

int main(int argc, char **argv)
{
    if (argc > 1) {
        yyin = fopen(argv[1], "rb");
        if (yyin == NULL) {
            fprintf(stderr, "cannot open %s\n", argv[1]);
            return 1;
        }
    }
    if (yyparse() != 0 || errors > 0) {
        printf("errors: %d\n", errors);
        return 0;
    }
    print_tree(root, 0);
    printf("---\n");
    exec_list(root);
    return 0;
}
