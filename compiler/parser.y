%{
/*
 * Mini-C parser and evaluator
 * Supports int, float, arithmetic, comparisons, if/else, while, and print.
 */

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ----------------------------- AST definitions ----------------------------- */

typedef enum {
    N_NUM,
    N_VAR,
    N_BIN,
    N_DECL,
    N_ASSIGN,
    N_PRINT,
    N_IF,
    N_WHILE,
    N_BLOCK
} NodeType;

typedef struct Node Node;

struct Node {
    NodeType type;
    double value;
    char *name;
    char op[3];
    Node *left;
    Node *right;
    Node *third;
    Node *next;
};

typedef struct {
    char name[64];
    double value;
} Variable;

/* ---------------------------- Parser declarations ------------------------- */

extern int yylex(void);
extern int yylineno;
extern FILE *yyin;

void yyerror(const char *message);

Node *program_root = NULL;
static Variable variables[256];
static int variable_count = 0;
static int runtime_error = 0;

/* ------------------------------ AST helpers -------------------------------- */

Node *create_node(NodeType type, Node *left, Node *right)
{
    Node *new_node = calloc(1, sizeof(Node));
    new_node->type = type;
    new_node->left = left;
    new_node->right = right;
    return new_node;
}

Node *create_number(double value)
{
    Node *new_node = create_node(N_NUM, NULL, NULL);
    new_node->value = value;
    return new_node;
}

Node *create_variable(char *name)
{
    Node *new_node = create_node(N_VAR, NULL, NULL);
    new_node->name = name;
    return new_node;
}

Node *create_operation(const char *operator, Node *left, Node *right)
{
    Node *new_node = create_node(N_BIN, left, right);
    strncpy(new_node->op, operator, sizeof(new_node->op) - 1);
    new_node->op[sizeof(new_node->op) - 1] = '\0';
    return new_node;
}

void append_statement(Node **head, Node *statement)
{
    if (*head == NULL) {
        *head = statement;
        return;
    }

    Node *current = *head;
    while (current->next != NULL) {
        current = current->next;
    }
    current->next = statement;
}

/* --------------------------- Variable management --------------------------- */

int find_variable(const char *name)
{
    for (int index = 0; index < variable_count; index++) {
        if (strcmp(variables[index].name, name) == 0) {
            return index;
        }
    }
    return -1;
}

double read_variable(const char *name)
{
    int index = find_variable(name);

    if (index < 0) {
        fprintf(stderr, "Runtime error: undefined variable '%s'\n", name);
        runtime_error = 1;
        return 0;
    }
    return variables[index].value;
}

void write_variable(const char *name, double value)
{
    int index = find_variable(name);

    if (index < 0 && variable_count < 256) {
        index = variable_count++;
        strncpy(variables[index].name, name, sizeof(variables[index].name) - 1);
        variables[index].name[sizeof(variables[index].name) - 1] = '\0';
    }

    if (index >= 0) {
        variables[index].value = value;
    }
}

/* ----------------------------- AST execution ------------------------------- */

double evaluate(Node *node);

void execute(Node *node)
{
    while (node != NULL && !runtime_error) {
        switch (node->type) {
        case N_DECL:
        case N_ASSIGN:
            write_variable(node->name, evaluate(node->left));
            break;

        case N_PRINT:
            printf("%g\n", evaluate(node->left));
            break;

        case N_IF:
            if (evaluate(node->left)) {
                execute(node->right);
            } else {
                execute(node->third);
            }
            break;

        case N_WHILE: {
            int guard = 0;

            while (evaluate(node->left) && !runtime_error) {
                execute(node->right);

                if (++guard > 100000) {
                    fprintf(stderr, "Runtime error: loop limit exceeded\n");
                    runtime_error = 1;
                }
            }
            break;
        }

        case N_BLOCK:
            execute(node->left);
            break;

        default:
            break;
        }

        node = node->next;
    }
}

double evaluate(Node *node)
{
    if (node == NULL) return 0;
    if (node->type == N_NUM) return node->value;
    if (node->type == N_VAR) return read_variable(node->name);

    if (node->type == N_BIN) {
        double left = evaluate(node->left);
        double right = evaluate(node->right);

        if (strcmp(node->op, "+") == 0) return left + right;
        if (strcmp(node->op, "-") == 0) return left - right;
        if (strcmp(node->op, "*") == 0) return left * right;

        if (strcmp(node->op, "/") == 0) {
            if (right == 0) {
                fprintf(stderr, "Runtime error: division by zero\n");
                runtime_error = 1;
                return 0;
            }
            return left / right;
        }

        if (strcmp(node->op, "%") == 0) {
            fprintf(stderr, "Runtime error: modulo is supported only for integers\n");
            runtime_error = 1;
            return 0;
        }

        if (strcmp(node->op, "<") == 0) return left < right;
        if (strcmp(node->op, "<=") == 0) return left <= right;
        if (strcmp(node->op, ">") == 0) return left > right;
        if (strcmp(node->op, ">=") == 0) return left >= right;
        if (strcmp(node->op, "==") == 0) return left == right;
        if (strcmp(node->op, "!=") == 0) return left != right;
    }

    return 0;
}

void free_tree(Node *node)
{
    if (node == NULL) return;

    free_tree(node->left);
    free_tree(node->right);
    free_tree(node->third);
    free_tree(node->next);
    free(node->name);
    free(node);
}

int run_program(void)
{
    execute(program_root);
    return runtime_error ? 1 : 0;
}
%}

/* ---------------------------- Bison declarations --------------------------- */

%expect 1

%code requires {
    typedef struct Node Node;
}

%union {
    double number;
    char *string;
    Node *node;
}

%token <number> NUMBER
%token <string> IDENTIFIER
%token INT FLOAT PRINT IF ELSE WHILE
%token EQ NE LE GE

%type <node> program statements statement block expression
%type <node> assignment declaration condition

%left EQ NE '<' '>' LE GE
%left '+' '-'
%left '*' '/' '%'
%right UMINUS

%%

/* -------------------------------- Grammar ---------------------------------- */

program
    : statements
      {
          program_root = $1;
      }
    ;

statements
    : /* empty */
      {
          $$ = NULL;
      }
    | statements statement
      {
          $$ = $1;
          append_statement(&$$, $2);
      }
    ;

statement
    : declaration ';'
      {
          $$ = $1;
      }
    | assignment ';'
      {
          $$ = $1;
      }
    | PRINT '(' expression ')' ';'
      {
          $$ = create_node(N_PRINT, $3, NULL);
      }
    | IF '(' condition ')' statement ELSE statement
      {
          $$ = create_node(N_IF, $3, $5);
          $$->third = $7;
      }
    | IF '(' condition ')' statement
      {
          $$ = create_node(N_IF, $3, $5);
      }
    | WHILE '(' condition ')' statement
      {
          $$ = create_node(N_WHILE, $3, $5);
      }
    | block
      {
          $$ = $1;
      }
    ;

block
    : '{' statements '}'
      {
          $$ = create_node(N_BLOCK, $2, NULL);
      }
    ;

declaration
    : INT IDENTIFIER '=' expression
      {
          $$ = create_node(N_DECL, $4, NULL);
          $$->name = $2;
      }
    | FLOAT IDENTIFIER '=' expression
      {
          $$ = create_node(N_DECL, $4, NULL);
          $$->name = $2;
      }
    ;

assignment
    : IDENTIFIER '=' expression
      {
          $$ = create_node(N_ASSIGN, $3, NULL);
          $$->name = $1;
      }
    ;

condition
    : expression
      {
          $$ = $1;
      }
    ;

expression
    : NUMBER
      {
          $$ = create_number($1);
      }
    | IDENTIFIER
      {
          $$ = create_variable($1);
      }
    | '(' expression ')'
      {
          $$ = $2;
      }
    | '-' expression %prec UMINUS
      {
          $$ = create_operation("-", create_number(0), $2);
      }
    | expression '+' expression
      {
          $$ = create_operation("+", $1, $3);
      }
    | expression '-' expression
      {
          $$ = create_operation("-", $1, $3);
      }
    | expression '*' expression
      {
          $$ = create_operation("*", $1, $3);
      }
    | expression '/' expression
      {
          $$ = create_operation("/", $1, $3);
      }
    | expression '%' expression
      {
          $$ = create_operation("%", $1, $3);
      }
    | expression '<' expression
      {
          $$ = create_operation("<", $1, $3);
      }
    | expression '>' expression
      {
          $$ = create_operation(">", $1, $3);
      }
    | expression LE expression
      {
          $$ = create_operation("<=", $1, $3);
      }
    | expression GE expression
      {
          $$ = create_operation(">=", $1, $3);
      }
    | expression EQ expression
      {
          $$ = create_operation("==", $1, $3);
      }
    | expression NE expression
      {
          $$ = create_operation("!=", $1, $3);
      }
    ;

%%

/* ------------------------------ Error handler ------------------------------- */

void yyerror(const char *message)
{
    fprintf(stderr, "Syntax error at line %d: %s\n", yylineno, message);
}
