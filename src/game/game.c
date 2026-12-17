#include "game.h"
#include <libdragon.h>

#include "platform/platform.h"
#include "player.h"
#include "engine/input.h"
#include "engine/room.h"
#include "engine/debug.h"

//Animation frame size defines
#define ANIM_FRAME_W 21
#define ANIM_FRAME_H 40

//Animation frame timing defines
#define ANIM_FRAME_DELAY 4
#define ANIM_FRAME_MAX 4
#define ANIM_ROWS 4


static sprite_t *sprite;
static player_t kris = {
    .x = 176,
    .y = 150,
    .direction = DIR_DOWN,
    .anim_frame = 0,
};


static void draw_player(void) {
    rdpq_sprite_blit(sprite, kris.x, kris.y, &(rdpq_blitparms_t){
    .s0 = kris.anim_frame * ANIM_FRAME_W,
    .t0 = kris.direction * ANIM_FRAME_H,
    .cx = ANIM_FRAME_W / 2,
    .cy = ANIM_FRAME_H,
    .width = ANIM_FRAME_W,
    .height = ANIM_FRAME_H,

});
}


void game_update(const input_t *in) {

    update_player_logic(&kris, &in->pads[0]);
}

void game_render(void) {

    if (sprite == NULL) {
        sprite = sprite_load("rom:/KRISWALK.sprite");
    }
    // Attach and clear the screen
    surface_t *disp = display_get();
    rdpq_attach_clear(disp, NULL);
    // Set render mode to the standard render mode
    rdpq_set_mode_standard();
    rdpq_mode_alphacompare(1);

    // Draw background
    room_draw_bg();

    // Draw props back
    for (int i = 0; i < room_current()->prop_count; i++) {
        const prop_t *p = &room_current()->props[i];
        if (p->flags & PROP_BACK) {
            gfx_draw(p->sprite_id, p->x, p->y);
        }
    }

    // Draw players, props and actors by order (y + h)
    room_t room = *room_current();
    bool player_drawn = false;
    for (int i = 0; i < room.prop_count; i++) {
        const prop_t *p = &room.props[i];
        if (p->flags & PROP_BACK) continue;

        if (!player_drawn && (kris.y) < (p->y + sprite_info[p->sprite_id].height)) {
            draw_player();
            player_drawn = true;
        }
        gfx_draw(room.props[i].sprite_id, room.props[i].x, room.props[i].y);
    }
    if (!player_drawn) {
        draw_player();
    }


    // TODO Draw UI
    dbg_draw_collisions(&room);

    // Detach the screen
    rdpq_detach_show();
}

