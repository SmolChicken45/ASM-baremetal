#include "common/rect.h"
#include "engine/room.h"
#include "game/sprites.h"

#define COUNT(a) (sizeof(a) / sizeof(a[0]))

static const rect_t kris_bedroom_walls[] = {
    {.x = 0, .y = 0, .width = 320, .height = 100},
    {.x = 0, .y = 0, .width = 39, .height = 240},
    {.x = 280, .y = 0, .width = 40, .height = 240},
    {.x = 0, .y = 200, .width = 144, .height = 40},
    {.x = 185, .y = 200, .width = 135, .height = 40}
};

static const bg_t kris_bedroom_bg = {
    .type = BG_IMAGE,
    {.image_id = SPR_KRIS_ROOM, .map = { .width = 320, .height = 240}}
};

static const prop_t kris_bedroom_props[] = {
    {.sprite_id = SPR_WINDOW_OPEN, .x = 147, .y = 42, .flags = PROP_BACK},
    {.sprite_id = SPR_SHEETS_CLOSE, .x = 233, .y = 100, .flags = 0},
    {.sprite_id = SPR_BLOOD, .x = 266, .y = 161, .flags = PROP_BACK},
    {.sprite_id = SPR_CAGE, .x = 235, .y = 165, .flags = PROP_SOLID},
    {.sprite_id = SPR_COMPUTER, .x = 45, .y = 173, .flags = PROP_SOLID},
};

static const trigger_t kris_bedroom_triggers[] = {
    {.rect.x = 0,.rect.y = 227,.rect.width = 320, .rect.height = 32, .type = 0, .arg = 0}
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