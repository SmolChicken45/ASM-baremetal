#include "sprites.h"

const sprite_info_t sprite_info[SPR_COUNT] = {
    [SPR_WINDOW_OPEN] = {.width = 34, .height = 41, .hitbox = {.x = 0, .y = 0, .width = 0, .height = 0}},
    [SPR_WINDOW_CLOSE] = {.width = 34, .height = 41, .hitbox = {.x = 0, .y = 0, .width = 0, .height = 0}},
    [SPR_SHEETS_OPEN] = {.width = 44, .height = 37, .hitbox = {.x = 0, .y = 0, .width = 0, .height = 0}},
    [SPR_SHEETS_CLOSE] = {.width = 44, .height = 37, .hitbox = {.x = 0, .y = 0, .width = 0, .height = 0}},
    [SPR_COMPUTER] = {.width = 45, .height = 26, .hitbox = {.x = 0, .y = 7, .width = 45, .height = 19}},
    [SPR_CAGE]  = {.width = 36, .height = 29, .hitbox = {.x = 8, .y = 10, .width = 29, .height = 20}},
    [SPR_BLOOD] = {.width = 11, .height = 12, .hitbox = {.x = 0, .y = 0, .width = 0, .height = 0}},
};