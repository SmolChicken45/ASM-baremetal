#include "sprite.h"
#include "camera.h"
#include "platform/platform.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240

void sprite_draw_screen(uint16_t sprite_id,int16_t x, int16_t y) {
    const sprite_def_t *def = &sprite_def[sprite_id];
    if (x + def->width <= 0 || x >= SCREEN_WIDTH ||
        y + def->height <= 0 || y >= SCREEN_HEIGHT) return;
    gfx_draw(sprite_id, x, y);
}

void sprite_draw_world(uint16_t sprite_id,int16_t x, int16_t y) {
    cam_t cam = camera_get();
    x -= cam.x;
    y -= cam.y;
    sprite_draw_screen(sprite_id, x, y);
}

void sprite_sheet_draw_world(uint16_t sprite_id, int16_t x, int16_t y, rect_t src) {
    cam_t cam = camera_get();
    x -= cam.x;
    y -= cam.y;
    gfx_sprite_blit(sprite_id, x, y, src);
}