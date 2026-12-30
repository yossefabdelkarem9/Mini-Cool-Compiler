#ifndef TOKENS_H
#define TOKENS_H

/* Token codes returned by yylex(). 0 means end of file. */
enum token {
    VAR = 258, DEF, RETURN, IF, THEN, ELSE, FI, WHILE, LOOP, POOL,
    PRINT, NOT, TRUE, FALSE,
    IDENT, INT, FLOAT, STRING,
    PLUS, MINUS, TIMES, DIVIDE, MOD,
    ASSIGN, EQ, NE, LT, LE, GT, GE,
    LPAREN, RPAREN, LBRACE, RBRACE, COMMA, SEMICOLON,
    ERROR
};

/* The value of IDENT, INT, FLOAT, STRING and ERROR tokens. */
typedef union {
    char *str;
} YYSTYPE;

extern YYSTYPE yylval;
extern int curr_lineno;

#endif
