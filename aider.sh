#!/bin/bash
# Voir et commander leur ordinateur depuis le VÔTRE.
#
#   ./aider.sh compte@ordinateur          la commande exacte est donnée par
#                                         ./aide-a-distance.sh, lancé chez eux
#   ./aider.sh compte@ordinateur --cle    renvoie votre clé
#
# Les options suivantes vont à gliff. Maj+Échap rend le clavier à votre ordinateur.
set -euo pipefail
[[ ${1:-} =~ ^[a-z_][a-z0-9_-]*@[A-Za-z0-9][A-Za-z0-9.-]*$ ]] || { sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
cible=$1; shift
compte=${cible%%@*} machine=${cible#*@}
cle=$HOME/.ssh/fastoche reglages=$HOME/.ssh/fastoche.conf
command -v gliff >/dev/null || { echo "Il manque gliff : omarchy pkg add gliff" >&2; exit 1; }

nouvelle=false
[[ ${1:-} != --cle ]] || { nouvelle=true; shift; }
install -d -m700 "$HOME/.ssh"
if [[ ! -f $cle ]]; then
  ssh-keygen -q -t ed25519 -N "" -C fastoche -f "$cle"
fi
if ! grep -qsxF "Host fastoche-$machine" "$reglages"; then
  printf 'Host fastoche-%s\n  HostName %s\n  User %s\n  IdentityFile %s\n  IdentitiesOnly yes\n  StrictHostKeyChecking accept-new\n  ConnectTimeout 10\n\n' \
    "$machine" "$machine" "$compte" "$cle" >>"$reglages"
  touch "$HOME/.ssh/config"; chmod 600 "$HOME/.ssh/config"
  grep -qxF "Include fastoche.conf" "$HOME/.ssh/config" || sed -i '1{h;s/.*/Include fastoche.conf/;p;g}' "$HOME/.ssh/config"
  [[ -s $HOME/.ssh/config ]] || echo "Include fastoche.conf" >"$HOME/.ssh/config"
  nouvelle=true
fi
if $nouvelle; then
  echo "Votre clé : $(ssh-keygen -lf "$cle.pub")"
  if [[ $machine =~ ^[0-9.]+$ ]]; then
    echo "À coller chez eux :"; cat "$cle.pub"
  elif command -v tailscale >/dev/null; then
    tailscale file cp "$cle.pub" "$machine:" 2>/dev/null || sudo tailscale file cp "$cle.pub" "$machine:"
    echo "Envoyée. Acceptez-la chez eux, puis relancez la même commande pour vous connecter."
  else
    echo "Il manque Tailscale : omarchy install service tailscale (même compte que chez eux)," >&2
    echo "puis : ./aider.sh $cible --cle" >&2
    exit 1
  fi
  exit
fi
exec gliff "$@" "fastoche-$machine"
