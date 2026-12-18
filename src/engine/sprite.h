#ifndef SPRITE_H
#define SPRITE_H
#include "common/rect.h"
#include "game/sprites.h"

typedef struct {
    uint16_t width, height;
    rect_t hitbox;
    uint16_t flags;
} sprite_def_t;

extern const sprite_def_t sprite_def[SPR_COUNT];

void sprite_draw_screen(uint16_t sprite_id,int16_t x, int16_t y);
void sprite_draw_world(uint16_t sprite_id,int16_t x, int16_t y);
void sprite_sheet_draw_world(uint16_t sprite_id, int16_t x, int16_t y, rect_t src);

#define SOLID (1u << 0)
#define BACKGROUND (1u << 1)

#endif //SPRITE_H
