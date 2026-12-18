#include "player.h"

#include "platform/platform.h"
#include "engine/collision.h"
#include "common/math.h"
#include "engine/sprite.h"

#define PLAYER_SPEED        2
#define ANIM_TICKS          4
#define ANIM_FRAME_DELAY    4
//Animation frame size defines
#define ANIM_FRAME_W 21
#define ANIM_FRAME_H 40

//Animation frame timing defines
#define ANIM_FRAME_DELAY 4
#define ANIM_FRAME_MAX 4
#define ANIM_ROWS 4

static uint8_t anim_ticks = 0;

static player_t kris;

void player_init() {
    kris.x = 176;
    kris.y = 120;
    kris.direction = DIR_DOWN;
    kris.anim_frame = 0;
    kris.hitbox = (rect_t){.x = 1, .y = 26, .width = 19, .height = 13};
    kris.sprite_id = SPR_KRIS;

    gfx_load(kris.sprite_id);
}

player_t *player_get(void) {
    return &kris;
}

void update_player_logic(const pad_t *pad, const room_t *room) {
    direction_t vert = DIR_NONE;
    direction_t horiz = DIR_NONE;

    // Keep the new position in memory
    int dx = 0, dy = 0;
    if (pad->held & BTN_UP || pad->stick_y > 15) {
        if (pad->held & BTN_UP) {
            dy -= PLAYER_SPEED;
        } else {
            dy -= map_and_clamp(pad->stick_y, PLAYER_SPEED);
        }
        vert = DIR_UP;
    } else if (pad->held & BTN_DOWN || pad->stick_y < -15) {
        if (pad->held & BTN_DOWN) {
            dy += PLAYER_SPEED;
        } else {
            dy -= map_and_clamp(pad->stick_y, PLAYER_SPEED);
        }
        vert = DIR_DOWN;
    }
    if (pad->held & BTN_LEFT || pad->stick_x < -15) {
        if (pad->held & BTN_LEFT) {
            dx -= PLAYER_SPEED;
        } else {
            dx += map_and_clamp(pad->stick_x, PLAYER_SPEED);
        }
        horiz = DIR_LEFT;
    } else if (pad->held & BTN_RIGHT || pad->stick_x > 15) {
        if (pad->held & BTN_RIGHT) {
            dx += PLAYER_SPEED;
        } else {
            dx += map_and_clamp(pad->stick_x, PLAYER_SPEED);
        }
        horiz = DIR_RIGHT;
    }

    // movement and solids

    rect_t hitbox = kris.hitbox;
    hitbox.x += kris.x;
    hitbox.y += kris.y;

    if (dx) {
        hitbox.x += dx;
        if (room_collision(&hitbox, room)) {
            hitbox.x -= dx;
            dx = 0;
        }
    }

    if (dy) {
        hitbox.y += dy;
        if (room_collision(&hitbox, room)) {
            hitbox.y -= dy;
            dy = 0;
        }
    }
    kris.x += dx;
    kris.y += dy;


    // reset the animation timer if not moving
    if (dx == 0 && dy == 0) {
        kris.anim_frame = 0;
        anim_ticks = 0;
    }

    if (kris.direction != vert && kris.direction != horiz) {
        if (vert == DIR_UP)     kris.direction = DIR_UP;
        else if (vert == DIR_DOWN) kris.direction = DIR_DOWN;
        else if (horiz == DIR_LEFT) kris.direction = DIR_LEFT;
        else if (horiz == DIR_RIGHT) kris.direction = DIR_RIGHT;
    }

    if (++anim_ticks >= ANIM_TICKS) {
        anim_ticks = 0;
        kris.anim_frame = (kris.anim_frame + 1) & (ANIM_FRAME_DELAY - 1);
    }

}


void draw_player(void) {
    rect_t src = {
        .x= kris.anim_frame * ANIM_FRAME_W,
        .y= kris.direction * ANIM_FRAME_H,
        .width = ANIM_FRAME_W, .height = ANIM_FRAME_H
    };
    sprite_sheet_draw_world(kris.sprite_id, kris.x, kris.y, src);
}

rect_t player_hitbox(void) {
    rect_t hitbox = kris.hitbox;
    hitbox.x += kris.x;
    hitbox.y += kris.y;
    return hitbox;
}