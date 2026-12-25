# L'aide à distance, première fois : un code, puis une vraie connexion. Les deux ordinateurs sont ici, reliés par le vrai dumbpipe.
source /projet/test/commun.sh

etat() { jq -r .etat ~/.local/state/fastoche/distance.json; }
code() { jq -r .code ~/.local/state/fastoche/code.json; }
d=~/.config/fastoche/bin/fastoche-distance
# L'ordinateur de la personne qui aide : un autre dossier personnel. Dans le bac, les
# fichiers de /etc/ssh n'ont pas leur vrai propriétaire : ssh ne lit que les nôtres.
aider() { HOME=/tmp/aideur /projet/aider.sh "$@"; }
ssh_aideur() { timeout 30 ssh -F /tmp/aideur/.ssh/fastoche.conf fastoche-maman "$@"; }

pendant_session() {
  mkdir -p /tmp/aideur /tmp/autre
  hyprctl dismissnotify >/dev/null
  # Le bac a déjà dumbpipe : ici, comme s'il manquait.
  ( export HOME=/tmp/vide; source /projet/lib/distance.sh; command() { return 1; }; poser_dumbpipe; "$DUMBPIPE" --version ) >/sortie/telechargement.txt 2>&1
  verifier "dumbpipe se télécharge" "grep -q '^dumbpipe 0' /sortie/telechargement.txt"
  cliquer 100 600; cliquer 145 22; cliquer 180 400; sleep 0.4; photo 0-aide
  cliquer 200 312; sleep 0.6; photo 1-a-preparer
  cliquer 200 212
  for _ in {1..20}; do [[ -n $(code) ]] && break; sleep 0.25; done; sleep 0.6; photo 2-code
  verifier "« Préparer » donne un code" '[[ $(code) =~ ^([0-9]{3}\ ){3}[0-9]{3}$ ]]'

  c=$(code); mauvais=$(tr 0-9 1-90 <<<"$c")
  sleep 3
  # Quelqu'un qui connaît l'adresse, mais pas le code.
  ( source /projet/lib/distance.sh; poser_dumbpipe; deriver "${c// /}"
    echo "fastoche1 $(printf 'a%.0s' {1..64}) ssh-ed25519 AAAA" | timeout 15 "$DUMBPIPE" connect "$(ticket "$(identifiant "$SECRET")")" >/dev/null 2>&1 )
  sleep 1
  verifier "sans le code, on n'est pas reconnu" '[[ ! -e ~/.config/fastoche/aideur/autorise && -n $(code) ]]'
  printf '%s\nMaman Été\n' "$mauvais" | HOME=/tmp/autre /projet/aider.sh >/sortie/mauvais.txt 2>&1 &
  printf '%s\nMaman\n' "$c" | aider >/sortie/bon.txt 2>&1
  verifier "avec le code, oui" 'jq -e .distance ~/.config/fastoche/aide.json >/dev/null && grep -q "C.est prêt" /sortie/bon.txt'
  verifier "le code ne sert qu'une fois" '[[ -z $(code) ]]'
  verifier "l'application « Aider Maman »" "grep -qx 'Exec=gliff fastoche-maman' /tmp/aideur/.local/share/applications/fastoche-aider-maman.desktop"
  sleep 0.5; photo 3-prete
  verifier "prête, mais rien ne tourne" '! pgrep -x sshd >/dev/null && ! pgrep dumbpipe -a | grep -q listen'

  cliquer 200 254; sleep 1; photo 4-ouverte
  verifier "leur bouton ouvre l'accès" '[[ $(etat) == ouverte ]] && pgrep -x sshd >/dev/null'
  sleep 3
  ssh_aideur id </dev/null >/sortie/ssh-id.txt 2>&1
  verifier "par la vraie connexion : une autre commande est refusée" "grep -q \"seul le partage d'écran\" /sortie/ssh-id.txt && ! grep -q uid= /sortie/ssh-id.txt"
  ssh-keygen -qt ed25519 -N "" -f /tmp/intrus
  sed 's|IdentityFile .*|IdentityFile /tmp/intrus|' /tmp/aideur/.ssh/fastoche.conf >/tmp/intrus.conf
  timeout 30 ssh -F /tmp/intrus.conf fastoche-maman "gliff-server --stdio" </dev/null >/sortie/ssh-intrus.txt 2>&1
  verifier "une autre clé est refusée" "grep -q 'Permission denied' /sortie/ssh-intrus.txt"

  "$d" oublier
  verifier "« oublier » efface tout" '[[ ! -e ~/.config/fastoche/aideur && $(jq .distance ~/.config/fastoche/aide.json) == false ]] && ! pgrep -x sshd >/dev/null'
  for _ in {1..60}; do [[ $(</sortie/mauvais.txt) == *réponse* ]] && break; sleep 0.5; done
  verifier "un mauvais code est refusé" "grep -q 'Pas de réponse' /sortie/mauvais.txt"
}
