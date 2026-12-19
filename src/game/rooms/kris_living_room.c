#include "rooms.h"
#include "common/rect.h"
#include "game/sprites.h"


static const wall_t kris_living_room_walls[] = {
    // {.x = 0, .y = 0, .width = 283, .height = 128},
    // {.x = 314, .y = 0, .width = 105, .height = 128},
    // {.x = 457, .y = 0, .width = 81, .height = 128},
    // {.x = 478, .y = 0, .width = 60, .height = 240},
    // {.x = 0, .y = 0, .width = 58, .height = 240},
    // {.x = 0, .y = 167, .width = 538, .height = 73}
};

static const bg_t kris_living_room_bg = {
    .type = BG_IMAGE,
    .image_id = SPR_KRIS_LIVING_ROOM,
    .tiles = NULL,
    .cols = 0,
    .rows = 0,
};

static const prop_t kris_living_room_props[] = {

};

static const trigger_t kris_living_room_triggers[] = {
    {
        .rect = {.x = 138, .y = 73, .width = 33, .height = 16},
        .type = TRIGGER_ROOM_TRANSITION,
        .args.room =  {.target = &kris_hallway, .spawn_x = 424, .spawn_y = 117 }
    },
    // {
    //     .rect = {.x = 419, .y = 107, .width = 38, .height = 16},
    //     .type = TRIGGER_ROOM_TRANSITION,
    //     .args.room =  {.target = &kris_bedroom, .spawn_x = 158, .spawn_y = 182 }
    // },
};

const room_t kris_living_room = {
    .width          = 707,
    .height         = 240,
    .bg             = kris_living_room_bg,
    .walls          = kris_living_room_walls,
    .props          = kris_living_room_props,
    .triggers       = kris_living_room_triggers,
    .wall_count     = COUNT(kris_living_room_walls),
    .prop_count     = COUNT(kris_living_room_props),
    .trigger_count  = COUNT(kris_living_room_triggers),
};