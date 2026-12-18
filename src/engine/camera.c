#include "camera.h"

static cam_t camera = {.x = 0, .y = 0};

void camera_update(const uint16_t x,const uint16_t y) {
    camera.x = x;
    camera.y = y;
}

cam_t camera_get(void) {
    return camera;
}

