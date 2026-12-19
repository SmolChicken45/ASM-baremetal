#include "rooms.h"
#include "common/rect.h"
#include "game/sprites.h"


static const wall_t kris_bedroom_walls[] = {
    {.n = 4, .v[0] = {.x = 0, .y = 0},   .v[1] = {.x = 320, .y = 0},   .v[2] = {.x = 320, .y = 100}, .v[3] = {.x = 0, .y = 100}, },
    {.n = 4, .v[0] = {.x = 0, .y = 0},   .v[1] = {.x = 39, .y = 0},    .v[2] = {.x = 39, .y = 240},  .v[3] = {.x = 0, .y = 240}, },
    {.n = 4, .v[0] = {.x = 280, .y = 0}, .v[1] = {.x = 320, .y = 0},   .v[2] = {.x = 320, .y = 240}, .v[3] = {.x = 280, .y = 240}, },
    {.n = 4, .v[0] = {.x = 0, .y = 200}, .v[1] = {.x = 144, .y = 200}, .v[2] = {.x = 144, .y = 240}, .v[3] = {.x = 0, .y = 240}, },
    {.n = 4, .v[0] = {.x = 185, .y = 200}, .v[1] = {.x = 320, .y = 200}, .v[2] = {.x = 320, .y = 240}, .v[3] = {.x = 185, .y = 240}, },
};

static const bg_t kris_bedroom_bg = {
    .type = BG_IMAGE,
    .image_id = SPR_KRIS_ROOM,
    .tiles = NULL,
    .cols = 0,
    .rows = 0,
};

static const prop_t kris_bedroom_props[] = {
    {.sprite_id = SPR_WINDOW_OPEN,      .x = 147,   .y = 42},
    {.sprite_id = SPR_SHEETS_CLOSE,     .x = 233,   .y = 100},
    {.sprite_id = SPR_BLOOD,            .x = 266,   .y = 161},
    {.sprite_id = SPR_CAGE,             .x = 235,   .y = 165},
    {.sprite_id = SPR_COMPUTER,         .x = 45,    .y = 173},
};

static const trigger_t kris_bedroom_triggers[] = {
    {
        .rect = {.x = 0, .y = 227, .width = 320, .height = 32},
        .type = TRIGGER_ROOM_TRANSITION,
        .args.room =  {.target = &kris_hallway, .spawn_x = 293, .spawn_y = 109 }
    }
};

const room_t kris_bedroom = {
    .width          = 320,
    .height         = 240,
    .bg             = kris_bedroom_bg,
    .walls          = kris_bedroom_walls,
    .props          = kris_bedroom_props,
    .triggers       = kris_bedroom_triggers,
    .wall_count     = COUNT(kris_bedroom_walls),
    .prop_count     = COUNT(kris_bedroom_props),
    .trigger_count  = COUNT(kris_bedroom_triggers),
};