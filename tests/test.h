#ifndef TEST_H
#define TEST_H
#include <stdio.h>

extern int tests_run, tests_failed;

#define CHECK(cond) do {
    tests_run++;
    if (!(cond)) {
        tests_failed++;
        printf("Test failed: %s\n", __FILE__, __LINE__, #cond);
    }
} while (0)

#endif //TEST_H
