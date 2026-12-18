#include "storage.h"
#include "platform/platform.h"

void platform_storage_init(void) {
    // Init DragonFS
    dfs_init(DFS_DEFAULT_LOCATION);

}
