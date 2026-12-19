#include "rect.h"
#include <libdragon.h>

#include "platform/platform.h"

#define DBG_LINE    2

void dbg_outline(int16_t x, int16_t y, int16_t w, int16_t h, color_t color) {
    gfx_fill_rect(x, y, w, DBG_LINE, color);
    gfx_fill_rect(x, y + h - DBG_LINE, w, DBG_LINE, color);
    gfx_fill_rect(x, y, DBG_LINE, h, color);
    gfx_fill_rect(x + w - DBG_LINE, y, DBG_LINE, h, color);
}

bool rect_intersects(const rect_t *a, const rect_t *b) {
    return !(a->x > b->x + b->width || a->x + a->width < b->x || a->y > b->y + b->height || a->y + a->height < b->y);
}

// Project n points onto axis (ax, ay) and return the min/max of the dot products.
static void project(const vec2_t *p, int n, int32_t ax, int32_t ay,
                    int32_t *mn, int32_t *mx)
{
    *mn = *mx = p[0].x * ax + p[0].y * ay;
    for (int i = 1; i < n; i++) {
        int32_t d = p[i].x * ax + p[i].y * ay;
        if (d < *mn) *mn = d;
        if (d > *mx) *mx = d;
    }
}

bool rect_vs_poly(rect_t r, const vec2_t *poly, int n)
{
    vec2_t rc[4] = {
        { r.x,       r.y       },
        { r.x + r.width, r.y       },
        { r.x + r.width, r.y + r.height },
        { r.x,       r.y + r.height },
    };

    // Axes 1 and 2: x and y (the rect's own edge normals).
    static const int32_t axes[2][2] = { {1, 0}, {0, 1} };
    for (int i = 0; i < 2; i++) {
        int32_t a0, a1, b0, b1;
        project(rc,   4, axes[i][0], axes[i][1], &a0, &a1);
        project(poly, n, axes[i][0], axes[i][1], &b0, &b1);
        if (a1 <= b0 || b1 <= a0) return false;   // gap -> no overlap
    }

    // Axes 3+: one per polygon edge (the edge's normal).
    for (int i = 0; i < n; i++) {
        vec2_t a = poly[i], b = poly[(i + 1) % n];
        int32_t nx = -(b.y - a.y), ny = b.x - a.x;
        int32_t a0, a1, b0, b1;
        project(rc,   4, nx, ny, &a0, &a1);
        project(poly, n, nx, ny, &b0, &b1);
        if (a1 <= b0 || b1 <= a0) return false;
    }
    return true;   // no separating axis found -> overlapping
}