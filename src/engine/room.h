#ifndef ROOM_H
#define ROOM_H
#include "stdint.h"
#include "common/rect.h"

typedef struct {
    rect_t rect;
    uint16_t type;
    uint16_t arg;
} trigger_t;

typedef struct {
    uint16_t sprite_id;
    uint16_t x, y;
    uint16_t flags;
} prop_t;

typedef enum {
    BG_IMAGE,
    BG_TILES
} bg_type_t;

typedef struct {
    bg_type_t type;
    union {
        uint16_t image_id;
        struct {
            const uint16_t *tiles;
            uint16_t width, height, tileset_id;
        } map;
    };
} bg_t;

typedef struct {
    uint16_t width, height;
    const bg_t bg;
    const rect_t *walls;
    const prop_t *props;
    const trigger_t *triggers;
    uint16_t wall_count, prop_count, trigger_count;
} room_t;

void room_load(const room_t *room);
void room_unload(void);
void room_draw_bg(void);
const room_t *room_current(void);

#define PROP_SOLID (1u << 0)
#define PROP_BACK (1u << 1)

rect_t prop_hitbox(const prop_t *p);

#endif //ROOM_H
