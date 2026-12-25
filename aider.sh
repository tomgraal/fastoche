#!/bin/bash
# Voir et commander leur ordinateur depuis le VÔTRE. Aucun compte, nulle part.
#
#   ./aider.sh            la première fois : demande le code affiché chez eux
#                         (Menu > J'ai besoin d'aide > Prise en main à distance)
#   ./aider.sh <nom>      ouvre leur écran, quand ils l'ont permis
#
# Ensuite l'application « Aider <nom> » suffit. Les options suivantes vont à gliff.
# Maj+Échap rend le clavier à votre ordinateur.
set -euo pipefail
source "$(dirname "$(realpath "$0")")/lib/distance.sh"
cle=$HOME/.ssh/fastoche reglages=$HOME/.ssh/fastoche.conf hotes=$HOME/.ssh/fastoche_hotes
applis=$HOME/.local/share/applications
erreur() { echo "$1" >&2; exit 1; }
command -v gliff >/dev/null || erreur "Il manque gliff : omarchy pkg add gliff"

if (($#)); then
  [[ $1 =~ ^[a-z0-9][a-z0-9-]*$ ]] || { sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
  nom=$1; shift
  grep -qsxF "Host fastoche-$nom" "$reglages" || erreur "« $nom » est inconnu. Lancez ./aider.sh sans rien derrière, et tapez son code."
  exec gliff "$@" "fastoche-$nom"
fi

read -rp "Le code affiché chez eux : " code
code=${code//[^0-9]/}
((${#code} == 12)) || erreur "Ce code a douze chiffres."
read -rp "Un nom pour cet ordinateur (exemple : maman) : " titre
nom=$(iconv -t ascii//TRANSLIT <<<"$titre" | tr A-Z a-z | tr -cs 'a-z0-9\n' - | sed 's/^-*//; s/-*$//')
[[ -n $nom ]] || erreur "Il faut un nom."

poser_dumbpipe || erreur "dumbpipe n'a pas pu être téléchargé : vérifiez la connexion à Internet."
install -d -m700 "$HOME/.ssh"
[[ -f $cle ]] || ssh-keygen -q -t ed25519 -N "" -C fastoche -f "$cle"
deriver "$code"
publique=$(cut -d' ' -f1,2 "$cle.pub")
echo "Recherche de leur ordinateur…"
reponse=$(timeout 30 "$DUMBPIPE" connect "$(ticket "$(identifiant "$SECRET")")" \
  <<<"fastoche1 $(signer "$publique") $publique" 2>/dev/null | head -c 2000) || true
read -r version compte id genre hote _ <<<"$reponse" || true
[[ ${version:-} == fastoche1 && $compte =~ ^[a-z_][a-z0-9_-]*$ && $id =~ ^[0-9a-f]{64}$ &&
  $genre == ssh-ed25519 && $hote =~ ^[A-Za-z0-9+/=]+$ ]] ||
  erreur "Pas de réponse. Le code est-il exact, et toujours affiché chez eux ?"

touch "$reglages" "$hotes" "$HOME/.ssh/config"; chmod 600 "$reglages" "$hotes" "$HOME/.ssh/config"
sed -i "/^Host fastoche-$nom\$/,/^\$/d" "$reglages"
sed -i "/^fastoche-$nom /d" "$hotes"
echo "fastoche-$nom $genre $hote" >>"$hotes"
cat >>"$reglages" <<FIN
Host fastoche-$nom
  User $compte
  IdentityFile $cle
  IdentitiesOnly yes
  HostKeyAlias fastoche-$nom
  UserKnownHostsFile $hotes
  StrictHostKeyChecking yes
  ProxyCommand $DUMBPIPE connect $(ticket "$id") 2>/dev/null
  ConnectTimeout 20
  ServerAliveInterval 4
  ServerAliveCountMax 2

FIN
if ! grep -qxF "Include fastoche.conf" "$HOME/.ssh/config"; then
  { echo "Include fastoche.conf"; cat "$HOME/.ssh/config"; } >"$HOME/.ssh/config.fastoche"
  chmod 600 "$HOME/.ssh/config.fastoche"; mv "$HOME/.ssh/config.fastoche" "$HOME/.ssh/config"
fi
mkdir -p "$applis"
printf '%s\n' '[Desktop Entry]' Type=Application "Name=Aider ${titre//[^[:alnum:] \'-]/}" Icon=gliff \
  "Exec=gliff fastoche-$nom" "Categories=Network;RemoteAccess;" >"$applis/fastoche-aider-$nom.desktop"
echo "C'est prêt. Quand ils auront cliqué sur « Laisser … prendre la main », ouvrez"
echo "l'application « Aider $titre » (ou : ./aider.sh $nom)."
