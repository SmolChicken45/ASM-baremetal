#ifndef GAME_H
#define GAME_H
#include "engine/input.h"

void game_start(void);

void game_update(const input_t *in);
void game_render(void);

#endif //ASM_BAREMETAL_GAME_H
