#include "rooms.h"
#include "common/rect.h"
#include "game/sprites.h"


static const wall_t kris_hallway_walls[] = {
    {.n = 4, .v[0] = {.x = 0, .y = 0},     .v[1] = {.x = 283, .y = 0},   .v[2] = {.x = 283, .y = 128}, .v[3] = {.x = 0, .y = 128}, },
    {.n = 4, .v[0] = {.x = 314, .y = 0},   .v[1] = {.x = 419, .y = 0},   .v[2] = {.x = 419, .y = 128}, .v[3] = {.x = 314, .y = 128}, },
    {.n = 4, .v[0] = {.x = 457, .y = 0},   .v[1] = {.x = 538, .y = 0},   .v[2] = {.x = 538, .y = 128}, .v[3] = {.x = 457, .y = 128}, },
    {.n = 4, .v[0] = {.x = 478, .y = 0},   .v[1] = {.x = 538, .y = 0},   .v[2] = {.x = 538, .y = 240}, .v[3] = {.x = 478, .y = 240}, },
    {.n = 4, .v[0] = {.x = 0, .y = 0},     .v[1] = {.x = 58, .y = 0},    .v[2] = {.x = 58, .y = 240},  .v[3] = {.x = 0, .y = 240}, },
    {.n = 4, .v[0] = {.x = 0, .y = 167},   .v[1] = {.x = 538, .y = 167}, .v[2] = {.x = 538, .y = 240}, .v[3] = {.x = 0, .y = 240}, },
};

static const bg_t kris_hallway_bg = {
    .type = BG_IMAGE,
    .image_id = SPR_KRIS_HALLWAY,
    .tiles = NULL,
    .cols = 0,
    .rows = 0,
};

static const prop_t kris_hallway_props[] = {

};

static const trigger_t kris_hallway_triggers[] = {
    {
        .rect = {.x = 283, .y = 113, .width = 31, .height = 14},
        .type = TRIGGER_ROOM_TRANSITION,
        .args.room =  {.target = &kris_bedroom, .spawn_x = 158, .spawn_y = 182 }
    },
    {
        .rect = {.x = 419, .y = 107, .width = 38, .height = 16},
        .type = TRIGGER_ROOM_TRANSITION,
        .args.room =  {.target = &kris_living_room, .spawn_x = 145, .spawn_y = 86 }
    },
};

const room_t kris_hallway = {
    .width          = 538,
    .height         = 240,
    .bg             = kris_hallway_bg,
    .walls          = kris_hallway_walls,
    .props          = kris_hallway_props,
    .triggers       = kris_hallway_triggers,
    .wall_count     = COUNT(kris_hallway_walls),
    .prop_count     = COUNT(kris_hallway_props),
    .trigger_count  = COUNT(kris_hallway_triggers),
};