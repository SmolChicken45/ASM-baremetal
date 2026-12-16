#ifndef PLATFORM_H
#define PLATFORM_H
#include "engine/input.h"

void platform_frame_begin(void);
void platform_frame_end(void);

void input_poll(input_t *in);

#endif// PLATFORM_H
