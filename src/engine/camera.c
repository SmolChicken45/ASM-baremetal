#include "camera.h"
#include "common/math.h"

#define SCREEN_WIDTH 320
#define SCREEN_HEIGHT 240

static cam_t camera = {.x = 0, .y = 0};

void camera_update(const player_t * player,const room_t * room) {
    camera.x = player->x - SCREEN_WIDTH / 2;
    camera.y = player->y - SCREEN_HEIGHT / 2;

    int max_x = room->width - SCREEN_WIDTH;
    int max_y = room->height - SCREEN_HEIGHT;

    camera.x = (max_x <= 0) ? max_x / 2 : clamp(camera.x, 0, max_x);
    camera.y = (max_y <= 0) ? max_y / 2 : clamp(camera.y ,0, max_y);

}

cam_t camera_get(void) {
    return camera;
}

