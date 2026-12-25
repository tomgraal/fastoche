# Se sert du bureau comme le feraient les parents.
source /projet/test/commun.sh

pendant_session() {
  hyprctl reload >/dev/null; sleep 1.5
  hyprctl configerrors >/sortie/configerrors.txt
  verifier "aucune erreur Hyprland" "! grep -q . <(sed '/^no errors$/d;/^\s*$/d' /sortie/configerrors.txt)"
  hyprctl dismissnotify >/dev/null; sleep 0.5
  photo 1-accueil
  verifier "sans Internet, l'accueil s'affiche sans météo" "[[ ! -e ~/.cache/fastoche/meteo.json ]] && hyprctl layers | grep -q fastoche-accueil"
  verifier "les dossiers sont en français" "[[ -d ~/Images && -d ~/Téléchargements && -d ~/Bureau && -d ~/Modèles && ! -e ~/Desktop && ! -e ~/Templates && $(xdg-user-dir DESKTOP) == ~/Bureau && ! -e ~/Pictures && $(xdg-user-dir PICTURES) == ~/Images ]]"

  f=org.gnome.Nautilus
  ouvrir $f; attendre $f; photo 2-documents
  adresse=$(champ $f .address); taille=$(champ $f '.size[0]')
  verifier "Documents s'ouvre en grand" "(( $taille > 900 ))"
  hyprctl eval "fastoche.agrandir(\"$adresse\")" >/sortie/agrandir.txt; sleep 1
  verifier "le bouton vert réduit" "(( $(champ $f '.size[0]') < $taille ))"
  photo 3-reduite
  hyprctl eval "fastoche.agrandir(\"$adresse\")" >/dev/null; sleep 1
  verifier "puis agrandit" "(( $(champ $f '.size[0]') == $taille ))"
  ~/.config/fastoche/bin/fastoche-accueil; sleep 1
  verifier "Accueil range les fenêtres" "[[ '$(champ $f .workspace.name)' == special:minimized ]]"
  ouvrir $f; sleep 1.5
  verifier "rouvrir ramène la même fenêtre" "[[ '$(hyprctl clients -j | jq '[.[]|select(.class=="org.gnome.Nautilus")]|length')' == 1 && '$(champ $f .workspace.id)' == 1 ]]"
  verifier "aucun raccourci Super courant" "! hyprctl binds -j | jq -e '.[] | select(.modmask == 64 and (.key | ascii_downcase | IN(\"a\",\"c\",\"v\",\"x\") | not))' >/dev/null"
}
