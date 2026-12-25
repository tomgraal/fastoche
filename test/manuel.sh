# Le mode d'emploi, depuis « J'ai besoin d'aide » : le sommaire et chaque fiche.
source /projet/test/commun.sh
panneau() { hyprctl layers | grep -q "namespace: fastoche-manuel"; }

pendant_session() {
  hyprctl dismissnotify >/dev/null
  cliquer 100 600; cliquer 145 22; cliquer 180 400; sleep 0.6; photo 0-aide
  cliquer 200 382; sleep 1; photo 1-sommaire
  verifier "« Mode d'emploi » ouvre le sommaire" "panneau"
  verifier "chaque fiche a son icône" 'for i in $(jq -r ".[].icone" ~/.config/fastoche/accueil/manuel.json); do [[ -f ~/.config/fastoche/icones/fastoche-$i.svg ]] || exit 1; done'
  cliquer 500 340; sleep 0.5; photo 2-fiche-1
  cliquer 958 823; sleep 0.5; photo 2-fiche-2
  verifier "« Fiche suivante » change la fiche" "! cmp -s /sortie/2-fiche-1.png /sortie/2-fiche-2.png"
  for ((i = 2; i < $(jq length ~/.config/fastoche/accueil/manuel.json); i++)); do
    quickshell ipc -p ~/.config/fastoche/accueil call manuel fiche "$i"; sleep 0.5; photo "2-fiche-$((i + 1))"
  done
  quickshell ipc -p ~/.config/fastoche/accueil call manuel afficher; sleep 0.5; photo 3-sommaire
  cliquer 960 865; sleep 0.5
  verifier "« Fermer » le ferme" "! panneau"
}
