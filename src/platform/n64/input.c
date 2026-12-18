#include "input.h"
#include "platform/platform.h"
#include "engine/input.h"

#include <joypad.h>

void platform_input_init(void) {
    joypad_init();
}

void input_poll(input_t *in) {
    joypad_poll();

    JOYPAD_PORT_FOREACH(port) {
        // Obtain the inputs
        joypad_inputs_t inputs = joypad_get_inputs(port);

        // Translate the inputs
        uint16_t held = 0;
        if (inputs.btn.a) held |= BTN_CONFIRM;
        if (inputs.btn.b) held |= BTN_CANCEL;
        if (inputs.btn.start) held |= BTN_MENU;
        if (inputs.btn.d_up) held |= BTN_UP;
        if (inputs.btn.d_down) held |= BTN_DOWN;
        if (inputs.btn.d_left) held |= BTN_LEFT;
        if (inputs.btn.d_right) held |= BTN_RIGHT;


        // Put the inputs into the pads
        pad_update(&in->pads[port], held);
        in->pads[port].stick_x = inputs.stick_x;
        in->pads[port].stick_y = inputs.stick_y;
    }
}