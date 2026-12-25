# L'écran « Services publics », puis chaque vrai site.
source /projet/test/commun.sh

pendant_session() {
  hyprctl dismissnotify >/dev/null
  ouvrir siiimple-services; sleep 1.5; photo 1-services
  verifier "Services publics affiche son écran" "hyprctl layers | grep -q siiimple-services"
  # Le premier clic ne fait que réveiller la souris, sur une zone vide.
  cliquer 100 600; cliquer 960 865; sleep 0.5
  verifier "un clic le ferme" "! hyprctl layers | grep -q siiimple-services"
  verifier "sans rien ouvrir" "! hyprctl clients | grep -q chrome-"
  while IFS=$'\t' read -r id nom hote; do
    ouvrir "$id"; sleep 4.5; photo "2-$id"
    verifier "$nom s'ouvre" "hyprctl clients | grep -qF 'class: chrome-${hote}__'"
  done < <(jq -r '.[] | [.id, .nom, (.url | split("/")[2])] | @tsv' ~/.config/siiimple/accueil/services.json)
}
