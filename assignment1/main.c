/* Driver: calls the scanner and prints one line for every token. */
#include <stdio.h>
#include <stdlib.h>
#include "tokens.h"

extern int yylex(void);
extern FILE *yyin;

static const char *token_name(int t)
{
    switch (t) {
    case VAR: return "VAR";       case DEF: return "DEF";
    case RETURN: return "RETURN"; case IF: return "IF";
    case THEN: return "THEN";     case ELSE: return "ELSE";
    case FI: return "FI";         case WHILE: return "WHILE";
    case LOOP: return "LOOP";     case POOL: return "POOL";
    case PRINT: return "PRINT";   case NOT: return "NOT";
    case TRUE: return "TRUE";     case FALSE: return "FALSE";
    case IDENT: return "IDENT";   case INT: return "INT";
    case FLOAT: return "FLOAT";   case STRING: return "STRING";
    case ERROR: return "ERROR";
    case PLUS: return "'+'";      case MINUS: return "'-'";
    case TIMES: return "'*'";     case DIVIDE: return "'/'";
    case MOD: return "'%'";       case ASSIGN: return "'='";
    case EQ: return "'=='";       case NE: return "'!='";
    case LT: return "'<'";        case LE: return "'<='";
    case GT: return "'>'";        case GE: return "'>='";
    case LPAREN: return "'('";    case RPAREN: return "')'";
    case LBRACE: return "'{'";    case RBRACE: return "'}'";
    case COMMA: return "','";     case SEMICOLON: return "';'";
    default: return "?";
    }
}

/* Print a string constant on one line, showing newlines etc. as escapes. */
static void print_string(const char *s)
{
    putchar('"');
    for (; *s; s++) {
        if (*s == '\n') printf("\\n");
        else if (*s == '\t') printf("\\t");
        else if (*s == '"') printf("\\\"");
        else if (*s == '\\') printf("\\\\");
        else putchar(*s);
    }
    putchar('"');
}

/* Print an error message; unprintable characters are shown in octal. */
static void print_message(const char *s)
{
    putchar('"');
    for (; *s; s++) {
        unsigned char c = (unsigned char)*s;
        if (c < 32 || c >= 127) printf("\\%03o", c);
        else putchar(c);
    }
    putchar('"');
}

int main(int argc, char **argv)
{
    int t;

    if (argc > 1) {
        yyin = fopen(argv[1], "rb");
        if (yyin == NULL) {
            fprintf(stderr, "cannot open %s\n", argv[1]);
            return 1;
        }
    }

    while ((t = yylex()) != 0) {
        printf("#%d %s", curr_lineno, token_name(t));
        if (t == IDENT || t == INT || t == FLOAT)
            printf(" %s", yylval.str);
        else if (t == STRING) { putchar(' '); print_string(yylval.str); }
        else if (t == ERROR)  { putchar(' '); print_message(yylval.str); }
        if (t == IDENT || t == INT || t == FLOAT || t == STRING || t == ERROR)
            free(yylval.str);
        putchar('\n');
    }
    return 0;
}
