parser: interp.c node.h parser.y scanner.l tree.c
	bison -d parser.y
	flex scanner.l
	gcc -Wall -o parser parser.tab.c lex.yy.c tree.c interp.c -lm

clean:
	rm -f parser lex.yy.c parser.tab.c parser.tab.h
