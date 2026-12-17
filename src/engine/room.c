#include "room.h"
#include "platform/platform.h"
#include <stddef.h>

static const room_t *current;

void room_load(const room_t *room) {
    current = room;
    gfx_load(current->bg.image_id);
    for (int i = 0; i < current->prop_count; i++) {
        gfx_load(current->props[i].sprite_id);
    }
}

const room_t *room_current(void) {
    return current;
}

void room_unload(void) {
    gfx_unload(current->bg.image_id);
    for (int i = 0; i < current->prop_count; i++) {
        gfx_unload(current->props[i].sprite_id);
    }
    current = NULL;
}

void room_draw_bg(void) {
    gfx_draw(current->bg.image_id, 0, 0);
}

rect_t prop_hitbox(const prop_t *p) {
    rect_t r = sprite_info[p->sprite_id].hitbox;
    r.x += p->x;
    r.y += p->y;
    return r;
}