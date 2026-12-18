#include "math.h"

int32_t map_and_clamp(int8_t input, int32_t constant) {
    if (input < -85) input = -85;
    if (input > 85) input = 85;

    return ((int32_t)input * constant) / 85;
}

int16_t clamp(int16_t value, int16_t min, int16_t max) {
    return value < min ? min : (value > max ? max : value);
}
