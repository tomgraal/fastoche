#!/bin/bash
# Prépare l'aide à distance. À lancer sur LEUR ordinateur, une seule fois, avec le
# vôtre à côté. Aussi dans Menu > J'ai besoin d'aide > Prise en main à distance.
#
#   ./aide-a-distance.sh                  par Internet, avec Tailscale
#   ./aide-a-distance.sh --reseau-local   seulement depuis la même box
#   ./aide-a-distance.sh --cle "ssh-…"    donner la clé au lieu de l'attendre
#   ./aide-a-distance.sh retirer          tout enlever
#
# Ensuite rien n'est ouvert : ils cliquent sur Menu > J'ai besoin d'aide > « Prise
# en main à distance » > « Laisser … prendre la main ». Seule la clé donnée ici entre.
set -euo pipefail
ici=$(cd "$(dirname "$0")" && pwd)
source "$ici/lib/commun.sh"

cles=$HOME/.ssh/authorized_keys
durci=/etc/ssh/sshd_config.d/10-fastoche.conf
prives=(10.0.0.0/8 172.16.0.0/12 192.168.0.0/16)
par_internet=true cle="" action=preparer
while (($#)); do
  case $1 in
    --reseau-local) par_internet=false ;;
    --cle) cle=${2:-}; shift ;;
    retirer) action=retirer ;;
    *) sed -n '2,11p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
  esac
  shift
done
((EUID != 0)) || erreur "lancez ce script avec leur compte, pas en root."
[[ -f $CONFIG/aide.json ]] || erreur "installez d'abord Fastoche : ./installer.sh"

oublier_cle() { [[ ! -f $cles ]] || sed -i '/ fastoche-distance$/d' "$cles"; }
bouton() { # montre ou cache le bouton de Menu > J'ai besoin d'aide
  jq --argjson d "$1" '.distance = $d' "$CONFIG/aide.json" >"$CONFIG/aide.json.tmp"
  mv "$CONFIG/aide.json.tmp" "$CONFIG/aide.json"
}
ouvrir_connexion() { # la page de connexion, dès que Tailscale en donne l'adresse
  local url
  for _ in {1..60}; do
    url=$(tailscale status --json 2>/dev/null | jq -r '.AuthURL // empty')
    [[ $url != https://* ]] || { xdg-open "$url" >/dev/null 2>&1; return; }
    sleep 1
  done
}
pare_feu() { # <allow|delete>
  command -v ufw >/dev/null || return 0
  local supprimer=() reseau
  [[ $1 != delete ]] || supprimer=(delete)
  if [[ $1 == delete ]] || $par_internet; then
    sudo ufw "${supprimer[@]}" allow in on tailscale0 to any port 22 proto tcp >/dev/null 2>&1 || [[ $1 == delete ]]
  fi
  if [[ $1 == delete ]] || ! $par_internet; then
    for reseau in "${prives[@]}"; do
      sudo ufw "${supprimer[@]}" allow in proto tcp from "$reseau" to any port 22 >/dev/null 2>&1 || [[ $1 == delete ]]
    done
  fi
}

if [[ $action == retirer ]]; then
  "$CONFIG/bin/fastoche-distance" fermer
  oublier_cle
  # Le serveur SSH n'est arrêté que si c'est nous qui l'avions démarré.
  if [[ -f $durci ]]; then
    pare_feu delete
    sudo rm -f "$durci"
    sudo systemctl disable --now sshd.service
  fi
  rm -f "$CONFIG/distance"
  bouton false
  etape "L'aide à distance est enlevée. Tailscale reste installé : « omarchy remove service tailscale » le retire."
  exit
fi

etape "Paquets"
if $par_internet; then
  poser_tailscale
  etape "Relier cet ordinateur au vôtre"
  echo "Dans la page qui s'ouvre, connectez-vous avec VOTRE compte Tailscale,"
  echo "le même que sur votre ordinateur (gratuit). Rien ne s'ouvre si c'est déjà fait."
  ouvrir_connexion & page=$!
  sudo tailscale up
  kill "$page" 2>/dev/null || true
  machine=$(tailscale ip -4 | head -1)
else
  omarchy-pkg-add openssh gliff
  machine=$(ip -4 route get 192.0.2.1 | sed -n 's/.* src \([0-9.]*\).*/\1/p')
fi

if [[ -z $cle ]]; then
  if $par_internet; then
    etape "Votre clé"
    echo "Sur VOTRE ordinateur, dans le dossier de Fastoche, lancez :"
    printf '\n    ./aider.sh %s@%s\n\nEn attente de la clé…\n' "$USER" "$machine"
    recu=$(mktemp -d)
    sudo tailscale file get --wait "$recu"
    cle=$(sudo cat "$recu"/*.pub)
    sudo rm -rf -- "$recu"
  else
    read -rp "Collez la clé affichée par « ./aider.sh $USER@$machine » sur votre ordinateur : " cle
  fi
fi
cle=${cle%$'\n'}
# Une seule clé publique, sans option devant.
[[ $cle != *$'\n'* && $cle =~ ^(ssh-ed25519|ssh-rsa|ecdsa-sha2-[a-z0-9]+|sk-[a-z0-9@.-]+)\ [A-Za-z0-9+/=]+(\ .*)?$ ]] &&
  empreinte=$(ssh-keygen -lf /dev/stdin <<<"$cle" 2>/dev/null) || erreur "ce n'est pas une clé publique SSH."
echo "Clé reçue : $empreinte"
if [[ -t 0 ]]; then
  read -rp "Est-ce bien celle affichée sur votre ordinateur ? [o/N] " reponse
  [[ $reponse == [oOyY]* ]] || erreur "clé refusée, rien n'a été ouvert."
fi

etape "Accès au seul partage d'écran"
install -d -m700 "$HOME/.ssh"
(umask 077; touch "$cles")
oublier_cle
[[ -z $(tail -c1 "$cles") ]] || echo >>"$cles"
depuis=""
! $par_internet || depuis='from="100.64.0.0/10,fd7a:115c:a1e0::/48",'
read -r genre valeur _ <<<"$cle"
printf 'restrict,%scommand="%s entrer" %s %s fastoche-distance\n' "$depuis" "$CONFIG/bin/fastoche-distance" "$genre" "$valeur" >>"$cles"

if [[ -f $durci ]] || ! systemctl is-enabled --quiet sshd.service 2>/dev/null; then
  sudo ssh-keygen -A >/dev/null
  sudo install -m644 /dev/stdin "$durci" <<'FIN'
# Écrit par Fastoche (aide-a-distance.sh) : des clés seulement, jamais de mot de passe.
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
FIN
  sudo sshd -t || { sudo rm -f "$durci"; erreur "sshd refuse ces réglages, rien n'a été ouvert."; }
  pare_feu allow
  sudo systemctl enable sshd.service
  sudo systemctl reload-or-restart sshd.service
else
  echo "Un serveur SSH tournait déjà ici : ses réglages et le pare-feu sont laissés tels quels."
fi
"$CONFIG/bin/fastoche-distance" fermer
touch "$CONFIG/distance"
bouton true

etape "C'est prêt."
echo "Quand ils auront besoin de vous : Menu > J'ai besoin d'aide > « Prise en main à distance »."
echo "Puis, sur votre ordinateur : ./aider.sh $USER@$machine"
! $par_internet || echo "Sur https://login.tailscale.com, désactivez l'expiration de la clé de « $(uname -n) », sinon l'accès s'arrête au bout de six mois."
