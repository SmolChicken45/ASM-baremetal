#include "video.h"
#include "platform/platform.h"
#include <libdragon.h>

void platform_video_init(void) {
    // Init display
    display_init(RESOLUTION_320x240, DEPTH_16_BPP, 3, GAMMA_NONE, FILTERS_RESAMPLE);
    // Init RDPQ
    rdpq_init();
}

void platform_frame_begin(void) {
    // Attach and clear the screen
    surface_t *disp = display_get();
    rdpq_attach_clear(disp, NULL);
    // Set render mode to the standard render mode
    rdpq_set_mode_standard();
    rdpq_mode_alphacompare(1);

}

void platform_frame_end(void) {
    // Detach the screen
    rdpq_detach_show();
}