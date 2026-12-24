# Partagé par les scénarios de test : part d'un Omarchy neuf et y installe siiimple.
# Le widget « Elsewhen » d'Omarchy écrit ses villes par défaut dans shell.json
# quand il apparaît dans une barre déjà affichée : elles ne comptent pas.
barre() { jq -S 'del(.. | .cities?)' ~/.config/omarchy/shell.json; }
# Réessaie quelques secondes : une machine chargée affiche plus lentement.
verifier() {
  local resultat="ÉCHEC "
  for _ in {1..8}; do eval "$2" && { resultat="ok    "; break; }; sleep 0.5; done
  echo "$resultat $1" | tee -a /sortie/resultats.txt
}
empreinte() { (cd ~ && find .config/hypr .config/omarchy .config/foot .config/alacritty .local/share/applications -type f ! -name shell.json -exec sha256sum {} + | sort -k2); }

avant_session() {
  : >/sortie/resultats.txt
  # Bureau, Images, Téléchargements… comme sur un vrai compte.
  xdg-user-dirs-update
  omarchy-theme-set catppuccin-latte >/dev/null 2>&1
  bash /usr/share/omarchy/install/user/default-keyring.sh
  mkdir -p ~/.config/omarchy ~/.local/state/omarchy/done ~/.config/siiimple
  echo fr >~/.config/omarchy/language
  touch ~/.local/state/omarchy/done/{first-run-user,finalize-user}
  # Un scénario qui met BANQUE="" part comme un premier démarrage.
  sed "s|^BANQUE_URL=.*|BANQUE_URL=\"${BANQUE-https://www.exemple.fr/}\"|;"' s|^AIDE_NOM=.*|AIDE_NOM="Camille"|; s|^AIDE_TELEPHONE=.*|AIDE_TELEPHONE="06 00 00 00 00"|' \
    /projet/reglages.exemple.conf >~/.config/siiimple/reglages.conf
  # L'échelle d'un portable courant ; l'écran invisible n'a pas de taille en
  # centimètres et Omarchy choisirait le double.
  echo 'hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1.25 })' >>~/.config/hypr/monitors.lua
  { empreinte; barre; } >/tmp/avant.txt
  /projet/installer.sh --sans-root >/sortie/installation.log 2>&1
  verifier "installation" "(( $? == 0 ))"
}

champ() { hyprctl clients -j | jq -r --arg c "$1" "first(.[] | select(.class == \$c)) | $2"; }
ouvrir() { ~/.config/siiimple/bin/siiimple-ouvrir "$1" >/dev/null 2>&1 & }
# attendre <classe> : la fenêtre est là et posée.
attendre() { for _ in {1..60}; do [[ $(champ "$1" .address) == 0x* ]] && break; sleep 0.25; done; sleep 1.2; }
