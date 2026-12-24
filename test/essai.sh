# Laisse la main : le bureau reste ouvert jusqu'à la fermeture de sa fenêtre.
BANQUE=""
source /projet/test/commun.sh

pendant_session() {
  hyprctl dismissnotify >/dev/null
  wait "$hyprland"
}
