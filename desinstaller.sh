#!/bin/bash
# Retire fastoche et remet le bureau tel qu'il était avant installer.sh.
# Les paquets ajoutés (Shotwell, Nautilus…) et la langue restent en place.
set -euo pipefail

ici=$(cd "$(dirname "$0")" && pwd)
source "$ici/lib/commun.sh"

((EUID != 0)) || erreur "lancez ce script avec le compte concerné, pas en root."
[[ -d $AVANT/maison ]] || erreur "aucune sauvegarde dans $AVANT : fastoche n'est pas installé."

# Plus personne ne peut entrer, même si cette sauvegarde est remise un jour.
[[ ! -x $CONFIG/bin/fastoche-distance ]] || "$CONFIG/bin/fastoche-distance" oublier
rm -rf -- "$HOME/.local/share/fastoche"

etape "Retour au bureau d'avant"
# L'accueil d'abord : il remettrait la barre de fastoche.
pkill -f "quickshell -n -p $CONFIG/accueil" 2>/dev/null || true
# L'état actuel est archivé, pas effacé : une application ajoutée depuis
# l'installation s'y retrouve.
archive=$ETAT/retire.$(date +%s)
for chemin in "${MODIFIES[@]}"; do
  if [[ -e $HOME/$chemin ]]; then
    mkdir -p "$archive/$(dirname "$chemin")"
    mv "$HOME/$chemin" "$archive/$chemin"
  fi
  [[ -e $AVANT/maison/$chemin ]] || continue
  mkdir -p "$(dirname "$HOME/$chemin")"
  cp -a "$AVANT/maison/$chemin" "$HOME/$chemin"
done

if [[ -f $AVANT/dossiers ]]; then
  while read -r anglais francais; do
    [[ ! -d $HOME/$francais || -e $HOME/$anglais ]] || mv "$HOME/$francais" "$HOME/$anglais"
  done <"$AVANT/dossiers"
fi

rm -rf -- "$PLUGIN" "$ICONES"/fastoche-*.svg

[[ ! -s $AVANT/texte-gtk ]] ||
  gsettings set org.gnome.desktop.interface text-scaling-factor "$(<"$AVANT/texte-gtk")" 2>/dev/null || true
if [[ -f $AVANT/shotwell ]]; then
  while read -r partie cle valeur; do [[ -z $valeur ]] || shotwell set "$partie" "$cle" "$valeur" || true; done <"$AVANT/shotwell"
fi
theme=$(cat "$AVANT/theme" 2>/dev/null || true)
omarchy-theme-set "${theme:-tokyo-night}"
rm -rf -- "$THEME"

for dossier in "${REGLES_NAVIGATEUR[@]}"; do
  [[ ! -f $dossier/fastoche.json ]] || sudo rm -f "$dossier/fastoche.json"
done

[[ ! -d /usr/local/share/fastoche ]] || sudo "$ici/demarrage/fastoche-demarrage" retirer

mv "$CONFIG" "$archive/fastoche"
[[ ! -d $FONDS ]] || mv "$FONDS" "$archive/fonds"
mv "$AVANT" "$archive/sauvegarde-restauree"
if dans_la_session; then hyprctl reload >/dev/null; fi

etape "C'est fait. Redémarrez l'ordinateur. (Ancien état : $archive)"
