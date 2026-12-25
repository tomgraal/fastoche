# L'éphéméride de l'accueil : la fête du jour, la météo et le soleil.
source /projet/test/commun.sh

meteo=~/.cache/fastoche/meteo.json

pendant_session() {
  hyprctl dismissnotify >/dev/null
  verifier "un saint pour chaque jour de l'année" "[[ \$(jq length ~/.config/fastoche/accueil/saints.json) == 366 ]]"
  # L'accueil lance le script en s'ouvrant ; le lieu est deviné d'après la connexion.
  for _ in {1..30}; do [[ -s $meteo ]] && break; sleep 0.5; done
  verifier "la météo arrive toute seule" "jq -e '(.temperature | numbers) and (.lever | test(\"^[0-9]{2}:[0-9]{2}\$\"))' $meteo >/dev/null"
  verifier "pour aujourd'hui" "[[ \$(jq -r .date $meteo) == \$(date +%F) ]]"
  sleep 1.5; photo 1-accueil
  sed -i 's/^VILLE=.*/VILLE="Barcelonnette"/' ~/.config/fastoche/reglages.conf
  ~/.config/fastoche/bin/fastoche-meteo maintenant
  verifier "VILLE choisit le lieu" "[[ \$(jq -r .ville $meteo) == Barcelonnette ]]"
  quickshell log -p ~/.config/fastoche/accueil >/sortie/accueil.log 2>&1
  verifier "l'accueil ne signale aucune erreur" "! grep -E '\.qml:[0-9]|TypeError|ReferenceError|Unable to assign' /sortie/accueil.log"
}
