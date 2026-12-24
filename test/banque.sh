# Premier démarrage : choisir sa banque, et arriver sur son vrai site.
BANQUE=""
source /projet/test/commun.sh

question() { hyprctl layers | grep -q siiimple-banque; }

pendant_session() {
  hyprctl dismissnotify >/dev/null
  verifier "la question est posée au premier démarrage" question
  photo 1-question
  # Le premier clic ne fait que réveiller la souris, sur une zone vide.
  cliquer 100 600; cliquer 822 878; photo 2-absente
  ~/.config/siiimple/bin/siiimple-banque demander >/dev/null 2>&1; sleep 0.5
  cliquer 1212 878
  verifier "Plus tard ferme la question" "! question"
  ~/.config/siiimple/bin/siiimple-ouvrir siiimple-banque; sleep 1.5
  verifier "le bouton Banque la repose" question
  cliquer 958 338; sleep 9; photo 3-banque
  classe=chrome-particuliers.sg.fr__-Default
  verifier "la banque choisie s'ouvre" "[[ '$(champ $classe .workspace.id)' == 1 ]]"
  verifier "elle est retenue" "grep -q 'BANQUE_URL=\"https://particuliers.sg.fr/\"' ~/.config/siiimple/reglages.conf"
  verifier "une adresse hors liste est refusée" "! ~/.config/siiimple/bin/siiimple-banque choisir inconnue"
  ouvrir siiimple-impots; sleep 6; photo 4-impots
  ouvrir siiimple-facebook; sleep 6; photo 5-facebook
  ouvrir siiimple-youtube; sleep 6; photo 6-youtube
  ouvrir omarchy-browser; sleep 4; photo 7-internet
  verifier "le bloqueur de publicités est installé" "ls -d ~/.config/{chromium,google-chrome}/Default/Extensions/ddkjiahejlhfcafbddmgiahcphecmpfh 2>/dev/null | grep -q ."
}
