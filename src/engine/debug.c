#include "debug.h"
#include "common/rect.h"
#include "engine/room.h"
#include <libdragon.h>
#include "camera.h"
#include "sprite.h"

static const color_t DBG_WALL = { .r = 0, .g = 0, .b = 255, .a = 255 };
static const color_t DBG_TRIGGER = { .r = 0, .g = 255, .b = 0, .a = 255 };

void dbg_draw_collisions(const room_t *room, const player_t *player) {
    cam_t cam = camera_get();
    for (int i = 0; i < room->wall_count; i++) {
        rect_t r = room->walls[i];
        r.x -= cam.x;
        r.y -= cam.y;
        dbg_outline(r.x, r.y, r.width, r.height, DBG_WALL);
    }

    for (int i = 0; i < room->prop_count; i++) {
        if (!(sprite_flags(&room->props[i]) & SOLID)) continue;
        rect_t r = prop_hitbox(&room->props[i]);
        r.x -= cam.x;
        r.y -= cam.y;
        dbg_outline(r.x, r.y, r.width, r.height, DBG_WALL);
    }

    player_t kris = *player_get();
    rect_t r = kris.hitbox;
    r.x += kris.x - cam.x;
    r.y += kris.y - cam.y;
    dbg_outline(r.x, r.y, r.width, r.height, DBG_WALL);

    for (int i = 0; i < room->trigger_count; i++) {
        r = room->triggers[i].rect;
        r.x -= cam.x;
        r.y -= cam.y;
        dbg_outline(r.x, r.y, r.width, r.height, DBG_TRIGGER);
    }
}
