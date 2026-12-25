// clic <largeur> <hauteur> : une souris virtuelle, par le protocole
// wlr-virtual-pointer. Lit « x y » ligne à ligne et y clique. Elle reste branchée
// comme une vraie : débranchée après chaque clic, les programmes ne la voient pas.
// Sert aux tests, dans le bac à sable.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>
#include <wayland-client.h>
#include "pointeur.h"

static struct zwlr_virtual_pointer_manager_v1 *gestion;

static void annonce(void *d, struct wl_registry *r, uint32_t nom, const char *i, uint32_t v) {
  if (!strcmp(i, zwlr_virtual_pointer_manager_v1_interface.name))
    gestion = wl_registry_bind(r, nom, &zwlr_virtual_pointer_manager_v1_interface, 1);
}
static void retrait(void *d, struct wl_registry *r, uint32_t nom) {}
static const struct wl_registry_listener ecoute = { annonce, retrait };

static uint32_t ms(void) {
  struct timespec t;
  clock_gettime(CLOCK_MONOTONIC, &t);
  return t.tv_sec * 1000 + t.tv_nsec / 1000000;
}

int main(int n, char **a) {
  if (n < 3) return 2;
  struct wl_display *ecran = wl_display_connect(NULL);
  if (!ecran) return 1;
  wl_registry_add_listener(wl_display_get_registry(ecran), &ecoute, NULL);
  wl_display_roundtrip(ecran);
  if (!gestion) return 1;
  struct zwlr_virtual_pointer_v1 *s = zwlr_virtual_pointer_manager_v1_create_virtual_pointer(gestion, NULL);
  wl_display_roundtrip(ecran);
  // Une ligne : « x y » pour un clic, « x y x2 y2 » pour tirer d'un point à l'autre.
  char ligne[100];
  int x, y, x2, y2, lus;
  while (fgets(ligne, sizeof ligne, stdin) && (lus = sscanf(ligne, "%d %d %d %d", &x, &y, &x2, &y2)) >= 2) {
    // En deux temps : l'élément sous la souris doit la voir arriver avant le clic.
    for (int i = 1; i >= 0; i--) {
      zwlr_virtual_pointer_v1_motion_absolute(s, ms(), x + i, y, atoi(a[1]), atoi(a[2]));
      zwlr_virtual_pointer_v1_frame(s);
      wl_display_roundtrip(ecran);
      usleep(120000);
    }
    for (int presse = 1; presse >= 0; presse--) {
      for (int i = 1; !presse && lus == 4 && i <= 20; i++) {
        zwlr_virtual_pointer_v1_motion_absolute(s, ms(), x + (x2 - x) * i / 20, y + (y2 - y) * i / 20, atoi(a[1]), atoi(a[2]));
        zwlr_virtual_pointer_v1_frame(s);
        wl_display_roundtrip(ecran);
        usleep(20000);
      }
      zwlr_virtual_pointer_v1_button(s, ms(), 0x110, presse);
      zwlr_virtual_pointer_v1_frame(s);
      wl_display_roundtrip(ecran);
      usleep(80000);
    }
  }
  return 0;
}
