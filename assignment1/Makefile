scanner: main.c scanner.l tokens.h
	flex scanner.l
	gcc -Wall -o scanner lex.yy.c main.c

clean:
	rm -f scanner lex.yy.c parser.tab.c parser.tab.h
