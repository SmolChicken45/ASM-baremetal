#ifndef CAMERA_H
#define CAMERA_H
#include <stdint.h>

typedef struct {
    uint16_t x, y;
} cam_t;

void camera_update(uint16_t x, uint16_t y);
cam_t camera_get(void);

#endif //CAMERA_H
