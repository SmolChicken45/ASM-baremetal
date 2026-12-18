#include "collision.h"

#include "sprite.h"

bool room_collision(const rect_t *hitbox, const room_t *room) {
    for (int i = 0; i < room->wall_count; i++) {
        if (rect_intersects(&room->walls[i], hitbox)) {
            return true;
        }
    }
    for (int i = 0; i < room->prop_count; i++) {
        const prop_t *prop = &room->props[i];
        if (!(sprite_flags(prop) & SOLID)) continue;
        rect_t pb = prop_hitbox(prop);
        if (rect_intersects(&pb, hitbox)) return true;
    }

    return false;
}