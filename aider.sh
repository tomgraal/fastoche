#!/bin/bash
# Voir et commander leur ordinateur depuis le VÔTRE.
#
#   ./aider.sh compte@ordinateur          l'adresse affichée chez eux : Menu > J'ai
#                                         besoin d'aide > Prise en main à distance
#   ./aider.sh compte@ordinateur --cle    renvoie votre clé
#
# Une fois la clé envoyée, l'application « Remote Omarchy » (gliff) suffit : tapez-y la
# même adresse. Les options suivantes vont à gliff. Maj+Échap rend le clavier à votre ordinateur.
set -euo pipefail
[[ ${1:-} =~ ^[a-z_][a-z0-9_-]*@[A-Za-z0-9][A-Za-z0-9.-]*$ ]] || { sed -n '2,9p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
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
if ! grep -qsxF "Host fastoche-$machine $machine" "$reglages"; then
  printf 'Host fastoche-%s %s\n  HostName %s\n  User %s\n  IdentityFile %s\n  IdentitiesOnly yes\n  StrictHostKeyChecking accept-new\n  ConnectTimeout 10\n\n' \
    "$machine" "$machine" "$machine" "$compte" "$cle" >>"$reglages"
  touch "$HOME/.ssh/config"; chmod 600 "$HOME/.ssh/config"
  grep -qxF "Include fastoche.conf" "$HOME/.ssh/config" || sed -i '1{h;s/.*/Include fastoche.conf/;p;g}' "$HOME/.ssh/config"
  [[ -s $HOME/.ssh/config ]] || echo "Include fastoche.conf" >"$HOME/.ssh/config"
  nouvelle=true
fi
if $nouvelle; then
  echo "Votre clé : $(ssh-keygen -lf "$cle.pub")"
  # 100.64.0.0/10 : une adresse Tailscale ; les autres sont celles du réseau de la maison.
  if [[ $machine =~ ^[0-9.]+$ && ! $machine =~ ^100\.(6[4-9]|[7-9][0-9]|1[01][0-9]|12[0-7])\. ]]; then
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
