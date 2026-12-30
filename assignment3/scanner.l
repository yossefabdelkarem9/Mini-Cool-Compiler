%{
/* Mini-Cool scanner (Assignment 1 + the keyword for). It returns tokens to the Bison parser. */
#include <stdlib.h>
#include <string.h>
#include "parser.tab.h"   /* token codes and yylval come from Bison */

/* The parser has its own yylex() that handles ERROR tokens. */
#define YY_DECL int scan_token(void)

#define MAX_STR 1024

int curr_lineno = 1;

static int  comment_depth = 0;
static char string_buf[MAX_STR + 1];
static int  string_len = 0;
static char *string_error = NULL;   /* first error of the current string */

/* Copy a text to the heap, because yytext is overwritten by the next token. */
static char *copy(const char *s)
{
    char *p = malloc(strlen(s) + 1);
    if (p == NULL) exit(2);
    strcpy(p, s);
    return p;
}

static void set_string_error(char *msg)
{
    if (string_error == NULL) string_error = msg;
}

static void add_char(char c)
{
    if (string_len < MAX_STR) string_buf[string_len++] = c;
    else set_string_error("String constant too long");
}

static int error_token(const char *msg)
{
    yylval.str = copy(msg);
    return ERROR;
}
%}

%option noyywrap nounput noinput never-interactive nodefault

%x COMMENT
%x STR

DIGIT   [0-9]
ID      [A-Za-z_][A-Za-z0-9_]*

%%

 /* ---------- whitespace and comments ---------- */
\n                      { curr_lineno++; }
[ \t\r\f\v]+            { /* skip */ }
"//".*                  { /* line comment: skip */ }

"/*"                    { comment_depth = 1; BEGIN(COMMENT); }
<COMMENT>"/*"           { comment_depth++; }
<COMMENT>"*/"           { if (--comment_depth == 0) BEGIN(INITIAL); }
<COMMENT>\n             { curr_lineno++; }
<COMMENT>.              { /* skip */ }
<COMMENT><<EOF>>        { BEGIN(INITIAL); return error_token("EOF in comment"); }
"*/"                    { return error_token("Unmatched */"); }

 /* ---------- keywords (must come before identifiers) ---------- */
(?i:var)                { return VAR; }
(?i:for)                { return FOR; }
(?i:def)                { return DEF; }
(?i:return)             { return RETURN; }
(?i:if)                 { return IF; }
(?i:then)               { return THEN; }
(?i:else)               { return ELSE; }
(?i:fi)                 { return FI; }
(?i:while)              { return WHILE; }
(?i:loop)               { return LOOP; }
(?i:pool)               { return POOL; }
(?i:print)              { return PRINT; }
(?i:not)                { return NOT; }
t(?i:rue)               { return TRUE; }
f(?i:alse)              { return FALSE; }

 /* ---------- identifiers and numbers ---------- */
{ID}                    { yylval.str = copy(yytext); return IDENT; }
{DIGIT}+                { yylval.str = copy(yytext); return INT; }
{DIGIT}+"."{DIGIT}+     { yylval.str = copy(yytext); return FLOAT; }

 /* ---------- operators and punctuation ---------- */
"=="                    { return EQ; }
"!="                    { return NE; }
"<="                    { return LE; }
">="                    { return GE; }
"<"                     { return LT; }
">"                     { return GT; }
"="                     { return ASSIGN; }
"+"                     { return PLUS; }
"-"                     { return MINUS; }
"*"                     { return TIMES; }
"/"                     { return DIVIDE; }
"%"                     { return MOD; }
"("                     { return LPAREN; }
")"                     { return RPAREN; }
"{"                     { return LBRACE; }
"}"                     { return RBRACE; }
","                     { return COMMA; }
";"                     { return SEMICOLON; }

 /* ---------- strings ---------- */
\"                      { string_len = 0; string_error = NULL; BEGIN(STR); }
<STR>\"                 {
                            BEGIN(INITIAL);
                            if (string_error) return error_token(string_error);
                            string_buf[string_len] = '\0';
                            yylval.str = copy(string_buf);
                            return STRING;
                        }
<STR>\r?\n              {
                            /* Put the newline back, so INITIAL counts it
                               after this error gets the current line. */
                            yyless(0);
                            BEGIN(INITIAL);
                            return error_token(string_error ? string_error
                                               : "Unterminated string constant");
                        }
<STR>\0                 { set_string_error("String contains null character"); }
<STR>\\n                { add_char('\n'); }
<STR>\\t                { add_char('\t'); }
<STR>\\\r?\n            { add_char('\n'); curr_lineno++; }
<STR>\\\0               { set_string_error("String contains null character"); }
<STR>\\.                { add_char(yytext[1]); }
<STR>\\                 { /* a backslash just before end of file */ }
<STR>.                  { add_char(yytext[0]); }
<STR><<EOF>>            {
                            BEGIN(INITIAL);
                            return error_token(string_error ? string_error
                                               : "EOF in string constant");
                        }

 /* ---------- anything else ---------- */
.                       {
                            /* The message is the character itself.
                               A null character is shown as \000. */
                            return error_token(yytext[0] ? yytext : "\\000");
                        }

%%
