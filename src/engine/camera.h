#ifndef CAMERA_H
#define CAMERA_H
#include <stdint.h>
#include "room.h"
#include "game/player.h"

typedef struct {
    uint16_t x, y;
} cam_t;

void camera_update(const player_t * player, const room_t * room);
cam_t camera_get(void);

#endif //CAMERA_H
