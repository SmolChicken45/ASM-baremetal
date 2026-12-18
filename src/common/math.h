#ifndef MATH_H
#define MATH_H
#include "stdint.h"

int32_t map_and_clamp(int8_t input, int32_t constant);
int16_t clamp(int16_t value, int16_t min, int16_t max);

#endif //MATH_H
