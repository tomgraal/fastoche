# Ouvre le navigateur, un site et les photos, et regarde leurs fenêtres.
source /projet/test/commun.sh

pendant_session() {
  hyprctl dismissnotify >/dev/null
  ouvrir org.gnome.Shotwell; attendre shotwell; photo 4-photos
  hyprctl clients -j | jq -r '.[] | [.class,.title,(.size|tostring)] | @tsv' >/sortie/fenetres.txt
  ouvrir siiimple-impots; sleep 6; photo 5-impots
  ouvrir omarchy-browser; sleep 5; photo 6-internet
  hyprctl clients -j | jq -r '.[] | [.class,.title,(.at|tostring),(.size|tostring),(.tags|tostring)] | @tsv' >>/sortie/fenetres.txt
}
