%{
/* Mini-Cool parser: checks the grammar and prints the kind of each statement. */
#include <stdio.h>
#include <stdlib.h>

extern int curr_lineno;
extern FILE *yyin;
int scan_token(void);          /* the Flex scanner */
int yylex(void);               /* what Bison calls */
void yyerror(const char *msg);

static int errors = 0;
%}

%union {
    char *str;
}

%token <str> IDENT INT FLOAT STRING ERROR
%token VAR DEF RETURN IF THEN ELSE FI WHILE LOOP POOL PRINT NOT TRUE FALSE
%token PLUS MINUS TIMES DIVIDE MOD
%token ASSIGN EQ NE LT LE GT GE
%token LPAREN RPAREN LBRACE RBRACE COMMA SEMICOLON

/* lowest precedence first */
%nonassoc LT LE GT GE EQ NE
%left PLUS MINUS
%left TIMES DIVIDE MOD

/* free the text of tokens thrown away during error recovery */
%destructor { free($$); } <str>

%%

program
    : stmts
    ;

stmts
    : %empty
    | stmts stmt
    ;

stmt
    : VAR IDENT SEMICOLON                   { printf("VAR %s\n", $2); free($2); }
    | VAR IDENT ASSIGN expr SEMICOLON       { printf("VAR %s\n", $2); free($2); }
    | IDENT ASSIGN expr SEMICOLON           { printf("ASSIGN %s\n", $1); free($1); }
    | PRINT LPAREN expr RPAREN SEMICOLON    { printf("PRINT\n"); }
    | IF expr THEN stmts FI                 { printf("IF\n"); }
    | IF expr THEN stmts ELSE stmts FI      { printf("IF\n"); }
    | LBRACE stmts RBRACE                   { printf("BLOCK\n"); }
    | error SEMICOLON                       /* skip to the next ; */
    ;

expr
    : INT                       { free($1); }
    | FLOAT                     { free($1); }
    | STRING                    { free($1); }
    | IDENT                     { free($1); }
    | TRUE
    | FALSE
    | LPAREN expr RPAREN
    | expr PLUS expr
    | expr MINUS expr
    | expr TIMES expr
    | expr DIVIDE expr
    | expr MOD expr
    | expr LT expr
    | expr LE expr
    | expr GT expr
    | expr GE expr
    | expr EQ expr
    | expr NE expr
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
    yyparse();
    printf("errors: %d\n", errors);
    return 0;
}
