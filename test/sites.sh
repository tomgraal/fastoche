# Ouvre les vrais sites, avec les règles du navigateur.
source /projet/test/commun.sh

pendant_session() {
  hyprctl dismissnotify >/dev/null
  ouvrir fastoche-impots; sleep 4; photo 4-impots
  ouvrir fastoche-facebook; sleep 4; photo 5-facebook
  ouvrir fastoche-youtube; sleep 4; photo 6-youtube
  ouvrir omarchy-browser; sleep 4; photo 7-internet
  verifier "le bloqueur de publicités est installé" "ls -d ~/.config/{chromium,google-chrome}/Default/Extensions/ddkjiahejlhfcafbddmgiahcphecmpfh 2>/dev/null | grep -q ."
}
