#include <stdio.h>

int yyparse(void);
int run_program(void);
extern FILE *yyin;

int main(void) {
    yyin = stdin;
    if (yyparse() != 0) return 2;
    return run_program();
}
