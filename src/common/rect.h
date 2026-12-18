#ifndef RECT_H
#define RECT_H
#include <libdragon.h>

typedef struct {
    int16_t x, y, width, height;
} rect_t;


bool rect_intersects(const rect_t *a, const rect_t *b);

void dbg_outline(int16_t x, int16_t y, int16_t w, int16_t h, color_t color);

#endif //RECT_H
