#ifndef PLAYER_H
#define PLAYER_H
#include <stdint.h>
#include <stddef.h>

#include "engine/room.h"
#include "engine/input.h"

typedef enum {
    DIR_NONE = -1,
    DIR_DOWN = 0,
    DIR_LEFT = 1,
    DIR_RIGHT = 2,
    DIR_UP = 3,
} direction_t;

typedef struct {
    uint16_t sprite_id;
    int32_t x, y;
    int32_t other[4];
    direction_t direction;
    int32_t anim_frame;
    rect_t hitbox;
} player_t;

void player_init(void);

void update_player_logic(const pad_t *pad, const room_t *room);
player_t *player_get(void);

void draw_player(void);
rect_t player_hitbox(void);

#endif // PLAYER_H
