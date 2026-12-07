%option noyywrap
%option yylineno
%{
#include "parser.tab.h"
#include <stdlib.h>
#include <string.h>

static char *duplicate_text(const char *text)
{
    size_t length = strlen(text) + 1;
    char *copy = malloc(length);

    if (copy != NULL) {
        memcpy(copy, text, length);
    }

    return copy;
}
%}
DIGIT [0-9]
ID [a-zA-Z_][a-zA-Z0-9_]*
%%
[ \t\r]+          ;
"//"[^\n]*       ;
"int"             { return INT; }
"float"           { return FLOAT; }
"print"           { return PRINT; }
"if"              { return IF; }
"else"            { return ELSE; }
"while"           { return WHILE; }
"=="              { return EQ; }
"!="              { return NE; }
"<="              { return LE; }
">="              { return GE; }
{DIGIT}+\.{DIGIT}+ { yylval.number=strtod(yytext,NULL); return NUMBER; }
{DIGIT}+          { yylval.number=strtod(yytext,NULL); return NUMBER; }
{ID}              { yylval.string=duplicate_text(yytext); return IDENTIFIER; }
\n                ;
[+*/%(){};=<>-]    { return yytext[0]; }
.                 { fprintf(stderr,"Syntax error at line %d: unexpected character '%s'\n",yylineno,yytext); }
%%
