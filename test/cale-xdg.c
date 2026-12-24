// sway annonce xdg_wm_base en version 5 et Hyprland, client, exige la 6. wlroots
// gère la 6 : cette cale, préchargée dans sway pour les tests, la lui fait annoncer.
#define _GNU_SOURCE
#include <dlfcn.h>
#include <stdint.h>

void *wlr_xdg_shell_create(void *display, uint32_t version) {
  void *(*vrai)(void *, uint32_t) = dlsym(RTLD_NEXT, "wlr_xdg_shell_create");
  return vrai(display, version < 6 ? 6 : version);
}
