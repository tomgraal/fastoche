# Ouvre le navigateur, un site et les photos, et regarde leurs fenêtres.
source /projet/test/commun.sh

pendant_session() {
  hyprctl dismissnotify >/dev/null
  # Le navigateur en premier : lancé après un site, il profiterait de Chromium déjà ouvert.
  ouvrir omarchy-browser; attendre chromium; photo 6-internet
  verifier "Internet s'ouvre" "[[ '$(champ chromium .workspace.id)' == 1 ]]"
  ouvrir org.gnome.Shotwell; attendre org.gnome.Shotwell; photo 4-photos
  verifier "Photos s'ouvre" "[[ '$(champ org.gnome.Shotwell .workspace.id)' == 1 ]]"
  hyprctl clients -j | jq -r '.[] | [.class,.title,(.size|tostring)] | @tsv' >/sortie/fenetres.txt
  ouvrir siiimple-impots; sleep 6; photo 5-impots
  verifier "Impôts s'ouvre" "hyprctl clients | grep -q 'class: chrome-www.impots.gouv.fr__'"
  hyprctl clients -j | jq -r '.[] | [.class,.title,(.at|tostring),(.size|tostring),(.tags|tostring)] | @tsv' >>/sortie/fenetres.txt
}
