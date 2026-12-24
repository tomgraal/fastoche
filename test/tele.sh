# De faux écrans branchés et débranchés, sur un ordinateur fixe puis un portable.
source /projet/test/commun.sh

panneau() { hyprctl layers | grep -q "namespace: siiimple-reglages"; }
etat() { ~/.config/siiimple/bin/siiimple-tele etat; }

pendant_session() {
  t=~/.config/siiimple/bin/siiimple-tele
  hyprctl dismissnotify >/dev/null
  verifier "sans télévision" "[[ '$(etat)' == absente ]]"
  hyprctl output create headless HDMI-A-9 >/dev/null; sleep 4; photo 1-branchee
  verifier "brancher la télévision pose la question" panneau
  hyprctl output remove HDMI-A-9 >/dev/null; sleep 3
  verifier "la débrancher retire la question" "[[ '$(etat)' == absente ]] && ! panneau"
  hyprctl output create headless HDMI-A-9 >/dev/null; sleep 4
  verifier "la rebrancher la repose" panneau
  $t pareil; sleep 2; hyprctl monitors all -j >/sortie/pareil.json
  verifier "la même image sur les deux" "[[ '$(etat)' == pareil ]]"
  # hyprctl ne sait pas retirer un écran simulé en copie : on défait d'abord la copie.
  rm -f ~/.local/state/omarchy/toggles/hypr/internal-monitor-mirror.lua; hyprctl reload >/dev/null; sleep 1.5
  hyprctl output remove HDMI-A-9 >/dev/null; sleep 1

  # Un portable : son écran s'appelle eDP-1, l'autre tient lieu de télévision.
  hyprctl output create headless eDP-1 >/dev/null; sleep 3
  $t pareil; sleep 2; hyprctl monitors all -j >/sortie/portable.json
  verifier "portable : la même image sur les deux" "[[ '$(etat)' == pareil ]]"
  $t tele; sleep 2; hyprctl monitors all -j >/sortie/portable-tele.json
  verifier "portable : seulement sur la télévision" "[[ '$(etat)' == tele ]]"
  $t pareil; sleep 2
  verifier "portable : retour à la même image" "[[ '$(etat)' == pareil ]]"
}
