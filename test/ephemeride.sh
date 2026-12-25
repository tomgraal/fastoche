# L'éphéméride de l'accueil : la fête du jour, la météo et le soleil.
source /projet/test/commun.sh

meteo=~/.cache/fastoche/meteo.json

pendant_session() {
  hyprctl dismissnotify >/dev/null
  verifier "des dictons pour tous les jours" "jq -e '(.tous | length) > 60 and (.jours | keys | all(test(\"^[01][0-9]-[0-3][0-9]$\")))' ~/.config/fastoche/accueil/dictons.json >/dev/null"
  verifier "un saint pour chaque jour de l'année" "[[ \$(jq length ~/.config/fastoche/accueil/saints.json) == 366 ]]"
  # L'accueil lance le script en s'ouvrant ; le lieu est deviné d'après la connexion.
  for _ in {1..30}; do [[ -s $meteo ]] && break; sleep 0.5; done
  verifier "la météo arrive toute seule" "jq -e '(.temperature | numbers) and (.lever | test(\"^[0-9]{2}:[0-9]{2}\$\"))' $meteo >/dev/null"
  verifier "pour aujourd'hui" "[[ \$(jq -r .date $meteo) == \$(date +%F) ]]"
  sleep 1.5; photo 1-accueil
  sed -i 's/^VILLE=.*/VILLE="Barcelonnette"/' ~/.config/fastoche/reglages.conf
  ~/.config/fastoche/bin/fastoche-meteo maintenant
  verifier "VILLE choisit le lieu" "[[ \$(jq -r .ville $meteo) == Barcelonnette ]]"
  # Réglages > Météo : taper une ville, la choisir.
  quickshell ipc -p ~/.config/fastoche/accueil call reglages afficher meteo; sleep 1.2
  verifier "Réglages > Météo s'affiche" "hyprctl layers | grep -q 'namespace: fastoche-reglages'"
  # Un seul wtype à la fois : son clavier virtuel perd la première touche, d'où Échap.
  wtype -k Escape "Saint-Martin"; sleep 3.5; photo 2-meteo-homonymes
  cliquer 960 415
  wtype -k Escape $(printf -- '-k BackSpace %.0s' {1..14}) "La Bréole"; sleep 3.5; photo 3-meteo-une-ville
  wtype -k Escape -k Return; sleep 3
  verifier "une seule ville : Entrée la choisit" "grep -qx 'VILLE=\"La Bréole\"' ~/.config/fastoche/reglages.conf"
  verifier "et la météo suit" "[[ \$(jq -r .ville $meteo) == 'La Bréole' ]]"
  verifier "puis le panneau se ferme" "! hyprctl layers | grep -q 'namespace: fastoche-reglages'"
  quickshell log -p ~/.config/fastoche/accueil >/sortie/accueil.log 2>&1
  verifier "l'accueil ne signale aucune erreur" "! grep -E '\.qml:[0-9]|TypeError|ReferenceError|Unable to assign' /sortie/accueil.log"
}
