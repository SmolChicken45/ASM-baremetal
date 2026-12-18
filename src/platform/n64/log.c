#include "log.h"
#include "platform/platform.h"

void platform_log_init(void) {
    // Init logging
    debug_init_usblog();
    debug_init_emulog();
}

