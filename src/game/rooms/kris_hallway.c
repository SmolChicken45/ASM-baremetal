#include "rooms.h"
#include "common/rect.h"
#include "game/sprites.h"


static const rect_t kris_hallway_walls[] = {
    {.x = 0, .y = 0, .width = 283, .height = 128},
    {.x = 314, .y = 0, .width = 105, .height = 128},
    {.x = 457, .y = 0, .width = 81, .height = 128},
    {.x = 478, .y = 0, .width = 60, .height = 240},
    {.x = 0, .y = 0, .width = 58, .height = 240},
    {.x = 0, .y = 167, .width = 538, .height = 73}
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
        .args.room =  {.target = &kris_bedroom, .spawn_x = 158, .spawn_y = 182 }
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