#ifndef COLLISION_H
#define COLLISION_H
#include "common/rect.h"
#include "room.h"

bool room_collision(const rect_t *hitbox, const room_t *room);

#endif //COLLISION_H
