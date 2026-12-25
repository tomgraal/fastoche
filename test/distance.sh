# L'aide à distance, une fois prête : fermée par défaut, ouverte par eux, et rien
# d'autre que l'écran. Voir appairage.sh pour la première fois.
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
  verifier "fermée au départ" '[[ $(etat) == fermee ]]'
  "$d" ouvrir 2>/dev/null
  verifier "personne de reconnu : rien ne s'ouvre" '[[ $(etat) == fermee ]]'
  entrer "gliff-server --stdio"
  verifier "fermée : personne n'entre" "[[ ! -s /tmp/lances ]]"

  a=~/.config/fastoche/aideur; mkdir -p "$a"
  ssh-keygen -qt ed25519 -N "" -f "$a/hote"; openssl rand -hex 32 >"$a/identite"
  echo "restrict $(cut -d' ' -f1,2 "$a/hote.pub")" >"$a/autorise"
  jq '.distance = true' ~/.config/fastoche/aide.json >/tmp/a && cp /tmp/a ~/.config/fastoche/aide.json; sleep 0.8
  cliquer 100 600; cliquer 145 22; cliquer 180 400; cliquer 200 312; sleep 0.4; cliquer 200 240; sleep 1; photo 4-ouverte
  verifier "leur bouton ouvre l'accès" '[[ $(etat) == ouverte ]] && pgrep -x sshd >/dev/null'

  for essai in "" bash "gliff-server --listen 0.0.0.0:1 --stdio" "gliff-server --stdio; id" 'gliff-server --stdio --output $(id)' \
    "gliff-server --stdio --output" "gliff-server" "/tmp/gliff-server --stdio" "gliff-server --stdio --allow-remote"; do entrer "$essai"; done
  verifier "tout le reste est refusé" "[[ ! -s /tmp/lances ]]"

  entrer "gliff-server --stdio --output DP-1 --video cpu" & sleep 1.5; photo 5-connectee
  verifier "l'écran est partagé" "grep -qx -- '--stdio --output DP-1 --video cpu' /tmp/lances"
  verifier "la barre sait qu'on regarde" '[[ $(etat) == connectee ]]'
  cliquer 330 22; sleep 1.5; photo 6-arretee
  verifier "« Arrêter » dans la barre ferme" '[[ $(etat) == fermee ]]'
  verifier "et coupe tout" "! pgrep -x 'gliff-server|sshd' >/dev/null"

  "$d" ouvrir; touch /tmp/bref; entrer "gliff-server --stdio"
  verifier "après son départ, l'accès reste ouvert" '[[ $(etat) == ouverte ]]'
  echo '{"etat":"ouverte","fin":1000}' >~/.local/state/fastoche/distance.json; : >/tmp/lances
  entrer "gliff-server --stdio"
  verifier "délai passé : personne n'entre" "[[ ! -s /tmp/lances ]]"
  for _ in {1..44}; do [[ $(etat) == fermee ]] && break; sleep 0.5; done
  verifier "délai passé : tout se referme seul" '[[ $(etat) == fermee ]] && ! pgrep -x sshd >/dev/null'
}
