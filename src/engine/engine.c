#include "engine.h"
#include "platform/platform.h"
#include "game/game.h"

void engine_run() {
    input_t in;


    for (;;) {
        platform_frame_begin();
        input_poll(&in);
        game_update(&in);
        game_render();
        platform_frame_end();
    }

}