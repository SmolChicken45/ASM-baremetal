#ifndef RECT_H
#define RECT_H
#include <libdragon.h>

typedef struct {
    uint16_t x, y, width, height;
} rect_t;


bool rect_intersects(const rect_t *a, const rect_t *b);

void dbg_outline(uint16_t x, uint16_t y, uint16_t w, uint16_t h, color_t color);

#endif //RECT_H
