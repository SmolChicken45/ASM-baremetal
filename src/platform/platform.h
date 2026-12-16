#ifndef PLATFORM_H
#define PLATFORM_H
#include "engine/input.h"
#include "game/sprites.h"

void platform_frame_begin(void);
void platform_frame_end(void);

void input_poll(input_t *in);

void gfx_load(uint16_t id) ;
void gfx_draw(uint16_t id, uint16_t x, uint16_t y);
void gfx_unload(uint16_t id);


#endif// PLATFORM_H
