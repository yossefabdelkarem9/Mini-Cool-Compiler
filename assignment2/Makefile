parser: parser.y scanner.l
	bison -d parser.y
	flex scanner.l
	gcc -Wall -o parser parser.tab.c lex.yy.c

clean:
	rm -f parser lex.yy.c parser.tab.c parser.tab.h
