#ifndef SPRITES_H
#define SPRITES_H
#include "stdint.h"
#include "common/rect.h"

typedef enum {
    SPR_KRIS_ROOM,
    SPR_WINDOW_OPEN,
    SPR_WINDOW_CLOSE,
    SPR_CAGE,
    SPR_BLOOD,
    SPR_SHEETS_OPEN,
    SPR_SHEETS_CLOSE,
    SPR_COMPUTER,
    SPR_COUNT
} sprite_id_t;

typedef struct {
    uint16_t width, height;
    rect_t hitbox;
} sprite_info_t;

extern const sprite_info_t sprite_info[SPR_COUNT];

#endif // SPRITES_H
