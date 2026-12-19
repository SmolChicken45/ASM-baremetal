#include "platform/platform.h"
#include <libdragon.h>
#include "game/sprites.h"
#include "common/rect.h"

static const char *const sprite_paths[SPR_COUNT] = {
    [SPR_KRIS]          = "rom:/KRISWALK.sprite",
    [SPR_WINDOW_OPEN]   = "rom:/window_open.sprite",
    [SPR_WINDOW_CLOSE]  = "rom:/window_closed.sprite",
    [SPR_CAGE]          = "rom:/soul_cage.sprite",
    [SPR_BLOOD]         = "rom:/blood.sprite",
    [SPR_SHEETS_OPEN]   = "rom:/bed_sheets_open.sprite",
    [SPR_SHEETS_CLOSE]  = "rom:/bed_sheets_closed.sprite",
    [SPR_COMPUTER]      = "rom:/kris_computer.sprite",
    [SPR_KRIS_ROOM]     = "rom:/kris_room.sprite",
    [SPR_KRIS_HALLWAY]  = "rom:/kris_hallway.sprite",
    [SPR_KRIS_LIVING_ROOM]  = "rom:/kris_living_room.sprite",
};
static sprite_t *loaded[SPR_COUNT];

void gfx_load(uint16_t id) {
    if (!loaded[id]) loaded[id] = sprite_load(sprite_paths[id]);
}

void gfx_draw(uint16_t id, int16_t x, int16_t y) {
    rdpq_sprite_blit(loaded[id], x, y, NULL);
}

void gfx_sprite_blit(uint16_t id, int16_t x, int16_t y, rect_t src) {
    rdpq_sprite_blit(loaded[id], x, y, &(rdpq_blitparms_t){
        .s0 = src.x,
        .t0 = src.y,
        .width = src.width,
        .height = src.height,
    });
}

void gfx_unload(uint16_t id) {
    if (loaded[id]) {
        sprite_free(loaded[id]);
        loaded[id] = NULL;
    }
}

void gfx_fill_rect(int16_t x, int16_t y, int16_t w, int16_t h, color_t color) {
    rdpq_set_mode_fill(color);
    rdpq_fill_rectangle(x, y, x + w, y + h);
}

void gfx_draw_line(int16_t x1, int16_t y1, int16_t x2, int16_t y2, color_t color) {
    rdpq_set_mode_fill(color);
}
