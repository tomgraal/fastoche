# Photos : clair, rempli tout seul, et qui se ferme. Puis une boîte de dialogue.
source /projet/test/commun.sh

active() { hyprctl activewindow -j | jq -r .class; }

pendant_session() {
  hyprctl dismissnotify >/dev/null
  images=$(xdg-user-dir PICTURES); mkdir -p "$images/Vacances"
  for n in 1 2 3; do magick -size 1600x1000 plasma:blue-green "$images/Vacances/photo$n.jpg"; done
  ouvrir org.gnome.Shotwell; attendre org.gnome.Shotwell; sleep 4; photo 1-photos
  verifier "pas de message de bienvenue" "[[ $(hyprctl clients -j | jq length) == 1 ]]"
  verifier "en clair" "(( $(magick /sortie/1-photos.png -crop 600x300+800+300 -colorspace Gray -format '%[fx:int(100*mean)]' info:) > 60 ))"
  verifier "les photos du dossier Images y sont" "sqlite3 ~/.local/share/shotwell/data/photo.db 'select count(*) from PhotoTable' | grep -qx 3"
  verifier "la fenêtre reste dans l'écran" '(( $(champ org.gnome.Shotwell ".at[0]") >= 0 && $(champ org.gnome.Shotwell ".size[0]") <= 1536 ))'
  # Le premier clic ne fait que réveiller la souris, sur une zone vide.
  cliquer 100 900; cliquer 42 78
  verifier "le bouton rouge ferme Photos" '[[ $(hyprctl clients -j | jq length) == 0 ]] && ! pgrep -x shotwell'

  # Une vraie boîte de dialogue : Édition > Préférences.
  ouvrir org.gnome.Shotwell; attendre org.gnome.Shotwell; sleep 1
  cliquer 160 128; cliquer 200 538; sleep 1; photo 2-boite
  hyprctl clients -j | jq -c '.[] | [.class, .title, .tags, .size, .focusHistoryID]' >/sortie/boite.txt
  verifier "une boîte de dialogue s'ouvre devant" '[[ $(hyprctl clients -j | jq length) == 2 && $(active) != org.gnome.Shotwell ]]'
  verifier "sans prendre tout l'écran" '(( $(hyprctl activewindow -j | jq ".size[0]") < 1300 ))'
  cliquer 100 900; sleep 0.6; photo 3-clic-derriere
  verifier "et y reste si on clique derrière" '[[ $(active) != org.gnome.Shotwell ]]'
  verifier "avec ses boutons visibles" '(( $(hyprctl activewindow -j | jq ".at[1]") >= 75 ))'
  hyprctl dispatch "hl.dsp.window.close({ window = \"address:$(hyprctl activewindow -j | jq -r .address)\" })" >/dev/null; sleep 1.5
  cliquer 42 78
  verifier "puis Photos se ferme" '[[ $(hyprctl clients -j | jq length) == 0 ]] && ! pgrep -x shotwell'
}
