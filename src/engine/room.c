#include "room.h"
#include "platform/platform.h"
#include "engine/sprite.h"

static const room_t *current;

void room_load(const room_t *room) {
    if (current != NULL) room_unload();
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
    sprite_draw_world(current->bg.image_id, 0, 0);
}

void room_draw_backprops(void) {
    for (int i = 0; i < current->prop_count; i++) {
        const prop_t *p = &current->props[i];
        if (sprite_flags(p) & BACKGROUND) {
            sprite_draw_world(p->sprite_id, p->x, p->y);
        }
    }
}
uint16_t sprite_flags(const prop_t *p) {
    return sprite_def[p->sprite_id].flags;
}

rect_t prop_hitbox(const prop_t *p) {
    rect_t r = sprite_def[p->sprite_id].hitbox;
    r.x += p->x;
    r.y += p->y;
    return r;
}