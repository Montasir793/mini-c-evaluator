# Mini-C Evaluator build automation
# Use GNU Make from Git Bash, MSYS2, MinGW, or another POSIX-compatible shell on Windows.

CC     ?= gcc
BISON  ?= bison
FLEX   ?= flex
CFLAGS ?= -std=c11 -Wall -Wextra

ifeq ($(OS),Windows_NT)
TARGET := mini_c.exe
RUN    := ./mini_c.exe
else
TARGET := mini_c
RUN    := ./mini_c
endif

BISON_C = parser.tab.c
BISON_H = parser.tab.h
LEX_C   = lex.yy.c

.PHONY: all build test test-arithmetic test-conditions test-loop test-error clean rebuild

all: $(TARGET)

build: all

$(BISON_C) $(BISON_H): parser.y
	$(BISON) -d -o $(BISON_C) parser.y

$(LEX_C): lexer.l $(BISON_H)
	$(FLEX) -o $(LEX_C) lexer.l

$(TARGET): $(BISON_C) $(LEX_C) main.c
	$(CC) $(CFLAGS) -o $(TARGET) $(BISON_C) $(LEX_C) main.c

# Run all smoke tests. A syntax-error test is expected to return a non-zero exit code,
# so it is printed separately instead of being part of the success-only chain.
test: test-arithmetic test-conditions test-loop
	@echo "--- syntax-error test (expected parser error) ---"
	@printf 'int value = 10\nprint(value);\n' | $(RUN) || true

# Expected output: 20
test-arithmetic: $(TARGET)
	@echo "--- arithmetic test ---"
	@printf 'int x = 12;\nint y = 4;\nprint(x + y * 2);\n' | $(RUN)

# Expected output: 1
test-conditions: $(TARGET)
	@echo "--- if/else test ---"
	@printf 'int marks = 76;\nif (marks >= 40) {\n print(1);\n} else {\n print(0);\n}\n' | $(RUN)

# Expected output: 1 2 3 4 5
test-loop: $(TARGET)
	@echo "--- while-loop test ---"
	@printf 'int count = 1;\nwhile (count <= 5) {\n print(count);\n count = count + 1;\n}\n' | $(RUN)

clean:
	$(RM) $(TARGET) $(BISON_C) $(BISON_H) $(LEX_C)

rebuild: clean all
