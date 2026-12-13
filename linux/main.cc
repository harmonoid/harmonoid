#include "my_application.h"

#include <malloc.h>

int main(int argc, char** argv) {
#ifdef __GLIBC__
  // glibc retains freed memory in per-thread arenas & raises its thresholds dynamically, which never returns it to the system.
  mallopt(M_ARENA_MAX, 2);
  mallopt(M_MMAP_THRESHOLD, 128 * 1024);
  mallopt(M_TRIM_THRESHOLD, 128 * 1024);
#endif

  g_autoptr(MyApplication) app = my_application_new();
  return g_application_run(G_APPLICATION(app), argc, argv);
}
