#include "engine.h"
#include "room.h"
#include "platform/platform.h"
#include "game/game.h"
#include "game/rooms/rooms.h"

void engine_run() {
    input_t in;

    room_load(&kris_bedroom);

    for (;;) {
        platform_frame_begin();
        input_poll(&in);
        game_update(&in);
        game_render();
        platform_frame_end();
    }

}