#include "game.h"
#include <libdragon.h>

#include "player.h"
#include "engine/input.h"
#include "engine/room.h"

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

    room_draw_bg();

    int row = 0;
    rdpq_sprite_blit(sprite, kris.x, kris.y, &(rdpq_blitparms_t){
        .s0 = kris.anim_frame * ANIM_FRAME_W,
        .t0 = kris.direction * ANIM_FRAME_H,
        .cx = ANIM_FRAME_W / 2,
        .cy = ANIM_FRAME_H,
        .width = ANIM_FRAME_W,
        .height = ANIM_FRAME_H,

    });
    // Detach the screen
    rdpq_detach_show();
}