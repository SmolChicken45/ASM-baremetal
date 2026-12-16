#ifndef INPUT_H
#define INPUT_H
#include "stdint.h"

typedef enum {
    BTN_LEFT    = 1 << 0,
    BTN_RIGHT   = 1 << 1,
    BTN_UP      = 1 << 2,
    BTN_DOWN    = 1 << 3,
    BTN_CONFIRM = 1 << 4,
    BTN_CANCEL  = 1 << 5,
    BTN_MENU    = 1 << 6,
} button_t;

typedef struct {
    uint16_t held;
    uint16_t pressed;
    uint16_t released;
    int8_t stick_x;
    int8_t stick_y;
} pad_t;

typedef struct {
    pad_t pads[4];
} input_t;

void pad_update(pad_t *p, uint16_t new_held);

#endif //INPUT_H
