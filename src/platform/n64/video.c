#include "video.h"
#include "platform/platform.h"
#include <libdragon.h>

void platform_frame_begin(void) {
    console_clear();
}

void platform_frame_end(void) {
    console_render();
}