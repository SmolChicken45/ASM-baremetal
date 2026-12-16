#include <libdragon.h>
#include "engine/engine.h"

int main(void) {
    // Init logging
    debug_init_usblog();
    debug_init_emulog();

    // Init display
    display_init(RESOLUTION_320x240, DEPTH_16_BPP, 3, GAMMA_NONE, FILTERS_RESAMPLE);

    // Init DragonFS
    dfs_init(DFS_DEFAULT_LOCATION);
    // Init RDPQ
    rdpq_init();
    // Init joypad
    joypad_init();


    engine_run();

}