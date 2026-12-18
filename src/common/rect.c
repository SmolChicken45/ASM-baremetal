#include "rect.h"
#include <libdragon.h>

#include "platform/platform.h"

#define DBG_LINE    2

void dbg_outline(uint16_t x, uint16_t y, uint16_t w, uint16_t h, color_t color) {
    gfx_fill_rect(x, y, w, DBG_LINE, color);
    gfx_fill_rect(x, y + h - DBG_LINE, w, DBG_LINE, color);
    gfx_fill_rect(x, y, DBG_LINE, h, color);
    gfx_fill_rect(x + w - DBG_LINE, y, DBG_LINE, h, color);
}

bool rect_intersects(const rect_t *a, const rect_t *b) {
    return !(a->x > b->x + b->width || a->x + a->width < b->x || a->y > b->y + b->height || a->y + a->height < b->y);
}