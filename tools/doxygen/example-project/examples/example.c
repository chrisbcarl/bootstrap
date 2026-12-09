// gcc -I./tools/doxygen/example-project/src -I./tools/doxygen/example-project/nested ./tools/doxygen/example-project/src/not-nested.c ./tools/doxygen/example-project/src/nested/display.c tools/doxygen/example-project/examples/example.c -o dist/main && dist/main

#include <stdio.h>
#include "not-nested.h"

int main(int argc, char *argv[]) {
    printf("factorial(8) = %d\n", factorial(8));
	return 0;
}
