# Premier clic sur « Banque » : choisir sa banque, et arriver sur son vrai site.
BANQUE=""
source /projet/test/commun.sh

choisies() { sed -n 's/^BANQUES="\(.*\)"/\1/p' ~/.config/fastoche/reglages.conf; }
question() { hyprctl layers | grep -q fastoche-banque; }

pendant_session() {
  hyprctl dismissnotify >/dev/null
  verifier "rien n'est demandé à l'ouverture de la session" "! question"
  ouvrir fastoche-banque; sleep 1.5
  verifier "le bouton Banque demande laquelle" question
  photo 1-question
  # Le premier clic ne fait que réveiller la souris, sur une zone vide.
  cliquer 100 600; cliquer 822 878; photo 2-absente
  cliquer 760 648; cliquer 760 648; sleep 0.3
  photo 2b-retour
  cliquer 1212 878
  verifier "Plus tard ferme la question" "! question"
  ~/.config/fastoche/bin/fastoche-ouvrir fastoche-banque; sleep 1.5
  verifier "et le bouton la repose" question
  cliquer 958 338; sleep 1; photo 3-une-banque
  verifier "la première est retenue" "[[ '$(choisies)' == societe-generale ]]"
  cliquer 679 667; sleep 0.5; photo 3b-ajouter
  cliquer 958 338; sleep 1
  verifier "la seconde aussi" "[[ '$(choisies)' == 'societe-generale bnp-paribas' ]]"
  cliquer 1329 719; sleep 0.5
  verifier "Fermer" "! question"
  ~/.config/fastoche/bin/fastoche-ouvrir fastoche-banque; sleep 1.5; photo 3c-plusieurs
  verifier "avec deux banques, le bouton demande laquelle" question
  cliquer 960 611; sleep 8; photo 3d-banque
  verifier "la banque cliquée s'ouvre" "[[ '$(champ chrome-mabanque.bnpparibas__-Default .workspace.id)' == 1 ]]"
  b=~/.config/fastoche/bin/fastoche-banque
  verifier "une banque hors liste est refusée" "! $b ajouter inconnue"
  $b ouvrir & sleep 1.5
  cliquer 1047 719; sleep 0.5; photo 3e-retirer
  cliquer 960 506; sleep 1; photo 3f-une-seule
  verifier "retirer" "[[ '$(choisies)' == bnp-paribas && ! -e ~/.local/share/applications/fastoche-banque-societe-generale.desktop ]]"
  verifier "avec une seule, on reste dans l'appli Banque" question
  cliquer 1329 667; sleep 0.5
  $b ouvrir & sleep 1.5
  verifier "et le bouton y revient, pour en ajouter" question
}
