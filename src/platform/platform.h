#ifndef PLATFORM_H
#define PLATFORM_H
#include "common/rect.h"
#include "engine/input.h"
#include <libdragon.h>

void platform_log_init(void);
void platform_video_init(void);
void platform_audio_init(void);
void platform_storage_init(void);
void platform_input_init(void);

void platform_frame_begin(void);
void platform_frame_end(void);

void input_poll(input_t *in);

void gfx_load(uint16_t id);
void gfx_draw(uint16_t id, int16_t x, int16_t y);
void gfx_sprite_blit(uint16_t sprite_id, int16_t x, int16_t y, rect_t src);
void gfx_unload(uint16_t id);
void gfx_fill_rect(int16_t x, int16_t y, int16_t w, int16_t h, color_t color);
void gfx_draw_line(int16_t x1, int16_t y1, int16_t x2, int16_t y2, color_t color);

#endif// PLATFORM_H
