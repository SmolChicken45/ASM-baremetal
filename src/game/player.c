#include "player.h"

#include "common/math.h"

#define PLAYER_SPEED        2
#define ANIM_TICKS          4
#define ANIM_FRAME_DELAY    4

static uint8_t anim_ticks = 0;

void update_player_logic(player_t *p, const pad_t *pad) {
    direction_t vert = DIR_NONE;
    direction_t horiz = DIR_NONE;

    if (pad->held & BTN_UP || pad->stick_y > 15) {
        if (pad->held & BTN_UP) {
            p->y -= PLAYER_SPEED;
        } else {
            p->y -= map_and_clamp(pad->stick_y, PLAYER_SPEED);
        }
        vert = DIR_UP;
    } else if (pad->held & BTN_DOWN || pad->stick_y < -15) {
        if (pad->held & BTN_DOWN) {
            p->y += PLAYER_SPEED;
        } else {
            p->y -= map_and_clamp(pad->stick_y, PLAYER_SPEED);
        }
        vert = DIR_DOWN;
    }
    if (pad->held & BTN_LEFT || pad->stick_x < -15) {
        if (pad->held & BTN_LEFT) {
            p->x -= PLAYER_SPEED;
        } else {
            p->x += map_and_clamp(pad->stick_x, PLAYER_SPEED);
        }
        horiz = DIR_LEFT;
    } else if (pad->held & BTN_RIGHT || pad->stick_x > 15) {
        if (pad->held & BTN_RIGHT) {
            p->x += PLAYER_SPEED;
        } else {
            p->x += map_and_clamp(pad->stick_x, PLAYER_SPEED);
        }
        horiz = DIR_RIGHT;
    }

    // reset the animation timer if not moving
    if (vert == DIR_NONE && horiz == DIR_NONE) {
        p->anim_frame = 0;
        anim_ticks = 0;
    }

    if (p->direction != vert && p->direction != horiz) {
        if (vert == DIR_UP)     p->direction = DIR_UP;
        else if (vert == DIR_DOWN) p->direction = DIR_DOWN;
        else if (horiz == DIR_LEFT) p->direction = DIR_LEFT;
        else if (horiz == DIR_RIGHT) p->direction = DIR_RIGHT;
    }

    if (++anim_ticks >= ANIM_TICKS) {
        anim_ticks = 0;
        p->anim_frame = (p->anim_frame + 1) & (ANIM_FRAME_DELAY - 1);
    }

}