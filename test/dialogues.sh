# Une boîte de dialogue récente (GTK 4) reste petite et devant son application.
# Celles des applications plus anciennes sont vues dans photos.sh.
source /projet/test/commun.sh

boite() { hyprctl clients -j | jq -r "first(.[] | select(.title == \"boite\")) | $1"; }

pendant_session() {
  hyprctl dismissnotify >/dev/null
  # Le premier clic ne fait que réveiller la souris, sur une zone vide.
  cliquer 100 900
  python3 /projet/test/dialogue.py >/dev/null 2>&1 & programme=$!
  for _ in {1..40}; do [[ $(boite .address) == 0x* ]] && break; sleep 0.25; done
  sleep 1; photo gtk4-1
  hyprctl clients -j >/sortie/gtk4.json
  verifier "la boîte reste petite" '(( $(boite ".size[0]") < 760 ))'
  cliquer 1700 850; sleep 0.5; photo gtk4-2
  verifier "elle reste devant" '[[ $(hyprctl activewindow -j | jq -r .title) == boite ]]'
  kill $programme; sleep 0.8
}
