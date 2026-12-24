# Laisse la main : le bureau reste ouvert jusqu'à la fermeture de sa fenêtre.
BANQUE=""
source /projet/test/commun.sh

pendant_session() {
  hyprctl dismissnotify >/dev/null
  # Hyprland continue sans écran quand sa fenêtre est fermée : c'est ici qu'on s'arrête.
  while hyprctl monitors 2>/dev/null | grep -q 'Monitor WAYLAND'; do sleep 1; done
}
