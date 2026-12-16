#include "input.h"


void pad_update(pad_t *p, uint16_t new_held) {
    p->pressed  = new_held & ~p->held;
    p->released = ~new_held & p->held;
    p->held     = new_held;
}