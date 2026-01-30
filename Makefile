CC = gcc
CFLAGS = -w -g
TARGET = compiler

# Use traditional lex/yacc commands
LEX = lex
YACC = yacc

all: $(TARGET)

$(TARGET): lex.yy.c y.tab.c symbol.c
	$(CC) $(CFLAGS) lex.yy.c y.tab.c symbol.c -o $(TARGET)

lex.yy.c: lex.l y.tab.h
	$(LEX) lex.l

y.tab.c y.tab.h: yacc.y
	$(YACC) -d yacc.y

clean:
	@echo "Cleaning generated files..."
	rm -f lex.yy.c y.tab.c y.tab.h yacc.tab.c yacc.tab.h
	rm -f $(TARGET) *.o
	rm -rf $(TARGET).dSYM compiler.dSYM *.dSYM
	rm -f y.output yacc.output  # Yacc debug output files
	rm -f *~ *.swp *.swo        # Editor backup files
	@echo "Clean complete!"

test: $(TARGET)
	@echo "Testing with input1.txt..."
	./$(TARGET) < input1.txt

test_all: $(TARGET)
	@echo "Running full test suite..."
	@for file in test_cases/*.txt; do \
		echo "--------------------------------------"; \
		echo "Testing $$file..."; \
		./$(TARGET) < $$file; \
	done