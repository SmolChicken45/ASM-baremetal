#include "engine.h"
#include "platform/platform.h"
#include "game/game.h"

static input_t in;

void engine_init() {
    // Subsystems Init
    platform_log_init();
    platform_video_init();
    platform_storage_init();
    platform_input_init();
    platform_audio_init();

    // Start the first Mode
    game_start();
}

void engine_run() {

    for (;;) {
        input_poll(&in);
        game_update(&in);
        game_render();
    }

}