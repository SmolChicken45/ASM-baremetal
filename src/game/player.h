#ifndef PLAYER_H
#define PLAYER_H
#include <stdint.h>
#include <stddef.h>
#include "engine/input.h"

typedef enum {
    DIR_NONE = -1,
    DIR_DOWN = 0,
    DIR_LEFT = 1,
    DIR_RIGHT = 2,
    DIR_UP = 3,
} direction_t;

typedef struct {
    int32_t x, y;
    int32_t other[4];
    direction_t direction;
    int32_t anim_frame;
} player_t;

void update_player_logic(player_t *p, const pad_t *pad);


#endif // PLAYER_H
