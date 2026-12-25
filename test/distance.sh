# L'aide à distance : fermée par défaut, ouverte par eux, et rien d'autre que l'écran.
source /projet/test/commun.sh

etat() { jq -r .etat ~/.local/state/fastoche/distance.json; }
d=~/.config/fastoche/bin/fastoche-distance
entrer() { SSH_ORIGINAL_COMMAND=$1 PATH=/tmp/faux:$PATH "$d" entrer >/dev/null 2>>/sortie/refus.txt; }

pendant_session() {
  # Un faux gliff-server, qui tourne jusqu'à ce qu'on l'arrête.
  mkdir -p /tmp/faux
  printf '#!/bin/bash\necho "$*" >>/tmp/lances\n[[ -e /tmp/bref ]] || while :; do sleep 0.2; done\n' >/tmp/faux/gliff-server
  chmod +x /tmp/faux/gliff-server; : >/tmp/lances

  hyprctl dismissnotify >/dev/null
  verifier "fermée au départ" "[[ $(etat) == fermee ]]"
  entrer "gliff-server --stdio"
  verifier "fermée : personne n'entre" "[[ ! -s /tmp/lances ]]"
  cliquer 100 600; cliquer 145 22; cliquer 180 400; cliquer 200 312; sleep 0.6; photo 1-pas-preparee
  cliquer 200 254; attendre org.omarchy.terminal; photo 1b-preparer
  verifier "« Préparer » ouvre la préparation" '[[ $(champ org.omarchy.terminal .address) == 0x* ]] && pgrep -f fastoche/aide-a-distance.sh >/dev/null'
  hyprctl dispatch "hl.dsp.window.close()" >/dev/null; pkill -f org.omarchy.terminal; sleep 1

  cliquer 1700 700; sleep 0.4
  jq '.distance = true' ~/.config/fastoche/aide.json >/tmp/a && cp /tmp/a ~/.config/fastoche/aide.json; sleep 0.8
  echo 100.101.102.103 >/tmp/adresse-tailscale
  verifier "l'adresse à donner" '[[ $("$d" adresse) == "$(id -un)@100.101.102.103" ]]'
  ( cd /projet; mkdir -p /tmp/aideur; HOME=/tmp/aideur ./aider.sh parent@100.101.102.103 >/sortie/aider.txt 2>&1 )
  verifier "ma clé part par Tailscale à cette adresse" "grep -q 'file cp .*fastoche.pub 100.101.102.103:' /tmp/tailscale-appels"
  verifier "Remote Omarchy trouve la clé avec la seule adresse" "ssh -F /tmp/aideur/.ssh/fastoche.conf -G parent@100.101.102.103 | grep -qx 'identityfile /tmp/aideur/.ssh/fastoche'"
  cliquer 145 22; cliquer 180 400; sleep 0.6; photo 2-aide
  cliquer 200 312; sleep 1; photo 2b-adresse
  cliquer 200 370; sleep 1; photo 3-ouverte
  verifier "leur bouton ouvre l'accès" '[[ $(etat) == ouverte ]]'

  for essai in "" bash "gliff-server --listen 0.0.0.0:1 --stdio" "gliff-server --stdio; id" 'gliff-server --stdio --output $(id)' \
    "gliff-server --stdio --output" "gliff-server" "/tmp/gliff-server --stdio" "gliff-server --stdio --allow-remote"; do entrer "$essai"; done
  verifier "tout le reste est refusé" "[[ ! -s /tmp/lances ]]"

  entrer "gliff-server --stdio --output DP-1 --video cpu" & sleep 1.5; photo 4-connectee
  verifier "l'écran est partagé" "grep -qx -- '--stdio --output DP-1 --video cpu' /tmp/lances"
  verifier "la barre sait qu'on regarde" '[[ $(etat) == connectee ]]'
  cliquer 330 22; sleep 1.5; photo 5-arretee
  verifier "« Arrêter » dans la barre ferme" '[[ $(etat) == fermee ]]'
  verifier "et coupe la connexion" "! pgrep -x gliff-server >/dev/null"

  "$d" ouvrir; touch /tmp/bref; entrer "gliff-server --stdio"
  verifier "après son départ, l'accès reste ouvert" '[[ $(etat) == ouverte ]]'
  echo '{"etat":"ouverte","fin":1000}' >~/.local/state/fastoche/distance.json; : >/tmp/lances
  entrer "gliff-server --stdio"
  verifier "délai passé : personne n'entre" "[[ ! -s /tmp/lances ]]"
  for _ in {1..44}; do [[ $(etat) == fermee ]] && break; sleep 0.5; done
  verifier "délai passé : tout se referme seul" '[[ $(etat) == fermee ]]'
}
