# Les gestes de souris qui, dans Omarchy, défont la barre pour de bon.
source /projet/test/commun.sh

prevue() { jq -e --slurpfile p ~/.config/fastoche/shell.json '.bar == $p[0].bar and .dock == $p[0].dock' ~/.config/omarchy/shell.json >/dev/null 2>&1; }
# defaire <nom> <commande> : le geste change bien la barre, puis elle revient.
defaire() {
  local vu=non
  eval "$2" &
  for _ in {1..80}; do prevue || { vu=oui; break; }; sleep 0.05; done
  wait $!
  verifier "$1 : le geste agit" "[[ $vu == oui ]]"
  verifier "$1 : la barre revient" prevue
  sleep 1.5; photo "$3"
  verifier "$1 : elle reste en place" prevue
}

pendant_session() {
  hyprctl dismissnotify >/dev/null
  cliquer 100 600; sleep 1
  verifier "barre prévue au départ" prevue
  defaire "tirer le menu hors de la barre" "tirer 145 22 300 500" 1-menu
  defaire "tirer la barre en bas" "tirer 500 22 960 1060" 2-bas
  # Ce que déclenchent un double-clic sur la barre et « retirer du dock ».
  defaire "changer l'aspect de la barre" "omarchy-bar background cycle" 3-aspect
  defaire "retirer Photos du dock" "omarchy-dock unpin org.gnome.Shotwell" 3b-dock
  cliquer 145 22; sleep 0.8; photo 4-menu-ouvert
}
