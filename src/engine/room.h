#ifndef ROOM_H
#define ROOM_H
#include "stdint.h"
#include "common/rect.h"


typedef struct {
    uint8_t n;
    vec2_t v[4];
} wall_t;

typedef enum {
    TRIGGER_NONE = 0,
    TRIGGER_ROOM_TRANSITION,
} trigger_type_t;

typedef struct room_t room_t;

typedef struct {
    const room_t *target;
    int16_t     spawn_x;
    int16_t     spawn_y;
} trigger_room_args_t;

typedef struct {
    rect_t rect;
    trigger_type_t type;
    union {
        trigger_room_args_t room;
    } args;
} trigger_t;

typedef struct {
    uint16_t sprite_id;
    uint16_t x, y;
} prop_t;

typedef enum {
    BG_IMAGE,
    BG_TILES
} bg_type_t;

typedef struct {
    bg_type_t type;
    uint16_t image_id;
    const uint16_t *tiles;
    uint16_t cols, rows;
} bg_t;

struct room_t {
    uint16_t width, height;
    const bg_t bg;
    const wall_t *walls;
    const prop_t *props;
    const trigger_t *triggers;
    uint16_t wall_count, prop_count, trigger_count;
};

void room_load(const room_t *room);
void room_unload(void);
void room_draw_bg(void);
void room_draw_backprops(void);
const room_t *room_current(void);

uint16_t sprite_flags(const prop_t *p);
rect_t prop_hitbox(const prop_t *p);

#endif //ROOM_H
