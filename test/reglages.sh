# Les réglages : fond d'écran, imprimante, téléphone, télévision, et l'accueil refermable.
source /projet/test/commun.sh

panneau() { hyprctl layers | grep -q "namespace: fastoche-$1"; }
page() { quickshell ipc -p ~/.config/fastoche/accueil call reglages afficher "$1"; sleep 1.2; }
fond() { readlink ~/.local/state/omarchy/current/background; }

pendant_session() {
  b=~/.config/fastoche/bin
  hyprctl dismissnotify >/dev/null
  for _ in {1..40}; do panneau accueil && break; sleep 0.25; done; sleep 1
  # Le premier clic ne fait que réveiller la souris, sur une zone vide.
  cliquer 100 600; photo 1-accueil
  cliquer 541 281; sleep 0.5; photo 1b-ferme
  verifier "le bouton rouge referme l'accueil" "! panneau accueil"
  cliquer 60 22; sleep 0.8
  verifier "cliquer sur Accueil le fait revenir" "panneau accueil"

  cliquer 145 22; cliquer 180 180; sleep 1.2; photo 2-reglages
  verifier "Menu > Réglages" "panneau reglages"
  # Une « photo de famille » dans le dossier Images.
  images=$(xdg-user-dir PICTURES); mkdir -p "$images/Été 2026"
  magick /usr/share/omarchy/themes/*/preview.png[0] -resize 1600x900! "$images/Été 2026/plage #1.jpg" 2>/dev/null ||
    magick -size 1600x900 plasma:orange-purple "$images/Été 2026/plage #1.jpg"
  rm -f "$images/Été 2026"/*-[1-9]*.jpg
  [[ -f $images/Été\ 2026/plage\ #1.jpg ]] || magick -size 1600x900 plasma:orange-purple "$images/Été 2026/plage #1.jpg"
  page fond; sleep 1; photo 3-fond
  avant=$(fond); cliquer 960 500; sleep 2; photo 3b-choisi
  verifier "cliquer une image change le fond" "[[ '$(fond)' != '$avant' ]]"
  $b/fastoche-fond mettre "$images/Été 2026/plage #1.jpg"; sleep 1.5
  verifier "une photo devient le fond" "[[ '$(fond)' == */backgrounds/fastoche/photo-*.jpg && -s '$(fond)' ]]"

  page telephone; photo 4-telephone
  $b/fastoche-telephone; verifier "aucun téléphone : c'est dit" "(( $? == 3 ))"
  # De faux téléphones : un verrouillé, puis un ouvert.
  mkdir -p /tmp/faux
  cat >/tmp/faux/gio <<'F'
#!/bin/bash
[[ $1 == mount && $2 == -li ]] && echo '    activation_root=mtp://Fabricant_Modele_123/'
[[ $1 == list && -e /tmp/ouvert ]] && echo 'Stockage interne'
exit 0
F
  printf '#!/bin/bash\necho "$@" >/tmp/nautilus.txt\n' >/tmp/faux/nautilus
  chmod +x /tmp/faux/*
  PATH=/tmp/faux:$PATH $b/fastoche-telephone; verifier "téléphone verrouillé : c'est dit" "(( $? == 4 ))"
  touch /tmp/ouvert; PATH=/tmp/faux:$PATH $b/fastoche-telephone; sleep 0.5
  verifier "téléphone déverrouillé : ses fichiers s'ouvrent" "grep -q mtp://Fabricant_Modele_123/ /tmp/nautilus.txt"

  page tele; photo 5-tele-absente
  cliquer 1066 607; sleep 0.5
  quickshell ipc -p ~/.config/fastoche/accueil call reglages afficher reglages; sleep 0.8
  cliquer 1300 400; attendre system-config-printer
  hyprctl clients -j | jq -r '.[].class' >/sortie/classes.txt; photo 6-imprimante
  verifier "Imprimante s'ouvre" "grep -qi printer /sortie/classes.txt"
  $b/fastoche-accueil; sleep 1
  page reglages; cliquer 1300 740; sleep 1.5; photo 8-tous
  verifier "« Tous les réglages » ouvre le menu d'Omarchy" "hyprctl layers | grep -q 'namespace: omarchy-menu'"
  omarchy-menu close >/dev/null 2>&1; sleep 0.5
  for p in network audio bluetooth; do omarchy-shell omarchy.$p open >/sortie/$p.txt 2>&1; sleep 1; photo 7-$p; omarchy-shell omarchy.$p hide >/dev/null 2>&1; sleep 0.4; done
}
