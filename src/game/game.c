#include "game.h"

#include "platform/platform.h"
#include "player.h"
#include "engine/input.h"
#include "engine/room.h"
#include "engine/debug.h"
#include "game/rooms/rooms.h"
#include "engine/sprite.h"



void game_start(void) {
    player_init();
    room_load(&kris_bedroom);
}

void game_update(const input_t *in) {

    room_t room = *room_current();

    update_player_logic(&in->pads[0], &room);
}

void game_render(void) {

    // Clear the Framebuffer
    platform_frame_begin();

    // Draw background
    room_draw_bg();

    // Draw props back
    room_draw_backprops();

    // Draw players, props and actors by order (y + h)
    room_t room = *room_current();
    player_t kris = *player_get();
    bool player_drawn = false;
    for (int i = 0; i < room.prop_count; i++) {
        const prop_t *p = &room.props[i];
        if (sprite_def[p->sprite_id].flags & BACKGROUND) continue;

        if (!player_drawn && (kris.y + 40) < (p->y + sprite_def[p->sprite_id].height)) {
            draw_player();
            player_drawn = true;
        }
        sprite_draw_world(room.props[i].sprite_id, room.props[i].x, room.props[i].y);
    }
    if (!player_drawn) {
        draw_player();
    }

    // Draw UI
    dbg_draw_collisions(&room, &kris);

    // Post the rendered Framebuffer
    platform_frame_end();
}

