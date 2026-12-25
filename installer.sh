#!/bin/bash
# Installe fastoche pour l'utilisateur courant, sur un Omarchy 4.6 ou plus récent.
#
#   ./installer.sh              tout installer (demande le mot de passe pour les paquets)
#   ./installer.sh --sans-root  sans paquets, langue, règles du navigateur ni logo de démarrage
#
# Tout fichier modifié est d'abord mis de côté : ./desinstaller.sh remet le
# bureau d'avant. Peut être relancé sans risque, par exemple après un changement
# de réglage ou une mise à jour du dépôt.
set -euo pipefail

ici=$(cd "$(dirname "$0")" && pwd)
source "$ici/lib/commun.sh"

racine_ok=true
for option in "$@"; do
  case $option in
    --sans-root) racine_ok=false ;;
    *) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2 ;;
  esac
done

((EUID != 0)) || erreur "lancez ce script avec le compte de vos parents, pas en root."
command -v omarchy-dock >/dev/null || erreur "Omarchy est introuvable, ou plus ancien que la version 4.6."
[[ -f $HYPR ]] || erreur "$HYPR est introuvable."
grep -q 'require("default.hypr.omarchy")' "$HYPR" ||
  erreur "$HYPR ne charge pas les réglages d'Omarchy à l'endroit attendu."

# Réglages --------------------------------------------------------------------

mkdir -p "$CONFIG"
if [[ ! -f $CONFIG/reglages.conf ]]; then
  cp "$ici/reglages.exemple.conf" "$CONFIG/reglages.conf"
  if [[ -t 0 ]]; then
    demander() {
      local reponse
      read -rp "$2 " reponse
      reponse=${reponse//[\"\\\$\`&|]/}
      sed -i "s|^$1=.*|$1=\"$reponse\"|" "$CONFIG/reglages.conf"
    }
    echo "Quelques questions (Entrée pour passer) :"
    until
      read -rp "Site où ils lisent leur courrier (exemple : mail.google.com) ? " site
      site=${site#http://}; site=${site#https://}
      [[ $site =~ ^([[:alnum:]._/?=-]+\.[[:alnum:]._/?=-]+)?$ ]]
    do echo "  Tapez l'adresse du site, pas leur adresse e-mail."; done
    sed -i "s|^COURRIER_URL=.*|COURRIER_URL=\"${site:+https://$site}\"|" "$CONFIG/reglages.conf"
    demander VILLE "Leur ville, pour la météo de l'accueil ?"
    demander AIDE_NOM "Prénom de la personne à appeler en cas de souci ?"
    demander AIDE_TELEPHONE "Son numéro de téléphone ?"
  fi
fi
BANQUE_URL="" COURRIER_URL="" AIDE_NOM="" AIDE_TELEPHONE="" TEXTE=15
source "$CONFIG/reglages.conf"
[[ $TEXTE =~ ^[0-9]+$ ]] && ((TEXTE >= 12 && TEXTE <= 20)) || erreur "TEXTE doit être un nombre entre 12 et 20."
for url in "$BANQUE_URL" "$COURRIER_URL"; do
  [[ -z $url || $url =~ ^https://[^[:space:]]+$ ]] || erreur "l'adresse « $url » doit commencer par https:// (dans $CONFIG/reglages.conf)."
done

# Paquets, langue et navigateur -------------------------------------------------

if $racine_ok; then
  etape "Paquets"
  # gvfs-gphoto2 et gvfs-afc : les photos des iPhone. ipp-usb : les imprimantes USB sans pilote.
  omarchy-pkg-add nautilus shotwell adwaita-fonts gvfs-gphoto2 gvfs-afc ipp-usb system-config-printer openssh gliff
  (source "$ici/lib/distance.sh"; poser_dumbpipe) || echo "  dumbpipe non téléchargé : il le sera à la première aide à distance." >&2
  # Une version précédente installait Tailscale.
  if [[ -f $ETAT/tailscale ]]; then sudo systemctl disable --now tailscaled.service || true; rm "$ETAT/tailscale"; fi
  if [[ $(omarchy-language) != fr ]]; then
    etape "Langue française"
    omarchy-language fr
  fi
  etape "Navigateur : anti-publicité, et plus de notifications de sites"
  for dossier in "${REGLES_NAVIGATEUR[@]}"; do
    sudo install -Dm644 "$ici/config/navigateur.json" "$dossier/fastoche.json"
  done
fi

# Sauvegarde --------------------------------------------------------------------

etape "Sauvegarde du bureau actuel"
sauvegarder

etape "Dossiers en français"
franciser_dossiers

# Fichiers de fastoche ------------------------------------------------------------

etape "Fichiers"
rm -rf -- "$CONFIG/icones" "$CONFIG/accueil" "$CONFIG/bin" "$CONFIG/lib" "$CONFIG/aide-a-distance.sh"
cp -r "$ici/config/icones" "$ici/config/accueil" "$ici/bin" "$ici/lib" "$CONFIG/"
cp "$ici/config/avant.lua" "$CONFIG/"
sed "s/@DOCK@/$((TEXTE * 51 / 12 + 8))/" "$ici/config/apres.lua" >"$CONFIG/apres.lua"
jq -n --arg nom "$AIDE_NOM" --arg telephone "$AIDE_TELEPHONE" \
  --argjson distance "$([[ -s $CONFIG/aideur/autorise ]] && echo true || echo false)" '$ARGS.named' >"$CONFIG/aide.json"

rm -rf -- "$PLUGIN" "$THEME"
mkdir -p "$(dirname "$PLUGIN")" "$(dirname "$THEME")"
cp -r "$ici/plugin" "$PLUGIN"
cp -r "$ici/theme" "$THEME"

# Applications ----------------------------------------------------------------------

mkdir -p "$APPLIS" "$ICONES"
rm -f -- "$APPLIS"/fastoche-*.desktop
cp "$ici"/config/icones/*.svg "$ICONES/"
gtk-update-icon-cache -qtf "$HOME/.local/share/icons/hicolor" 2>/dev/null || true

accueil='[]'
# ajouter <identifiant> <nom> <icône> : sur l'écran d'accueil et dans le dock.
ajouter() {
  accueil=$(jq -c --arg id "$1" --arg nom "$2" --arg icone "fastoche-$3" '. + [$ARGS.named]' <<<"$accueil")
}
# renommer <identifiant> <nom> <icône> [ailleurs] : une appli installée, sous un
# nom clair. « ailleurs » : seulement dans « Toutes les applications ».
renommer() {
  local source
  source=$(trouver_appli "$1") || { echo "  $2 : application $1 absente, bouton ignoré"; return 0; }
  sed -E "/^(Name|GenericName|Comment)(\[[^]]*\])?=/d; /^\[Desktop Entry\]/a Name=$2" "$source" |
    sed -E "s|^Icon=.*|Icon=fastoche-$3|" >"$APPLIS/.fastoche.tmp"
  mv "$APPLIS/.fastoche.tmp" "$APPLIS/$1.desktop"
  [[ ${4:-} == ailleurs ]] || ajouter "$1" "$2" "$3"
}
# site <identifiant> <nom> <icône> <adresse> : un site dans sa propre fenêtre,
# trouvable dans « Toutes les applications ».
site() {
  omarchy-webapp-install "$1" "$4" "fastoche-$3" >/dev/null
  sed -i "s/^Name=.*/Name=$2/; s/^Comment=.*/Comment=$2/" "$APPLIS/$1.desktop"
}

renommer omarchy-browser "Internet" internet
[[ -z $COURRIER_URL ]] || { site fastoche-courrier "Courrier" courrier "$COURRIER_URL"; ajouter fastoche-courrier "Courrier" courrier; }
"$CONFIG/bin/fastoche-banque" lanceur
ajouter fastoche-banque "Banque" banque
while IFS=$'\t' read -r id nom icone url; do
  site "$id" "$nom" "$icone" "$url"
done < <(jq -r '.[] | [.id, .nom, .icone, .url] | @tsv' "$CONFIG/accueil/services.json")
printf '%s\n' '[Desktop Entry]' Type=Application "Name=Services publics" Icon=fastoche-services \
  "Exec=\"$CONFIG/bin/fastoche-panneau\" services afficher" >"$APPLIS/fastoche-services.desktop"
ajouter fastoche-impots "Impôts" impots
ajouter fastoche-services "Services publics" services
site fastoche-facebook "Facebook" facebook https://www.facebook.com/
ajouter fastoche-facebook "Facebook" facebook
site fastoche-youtube "YouTube" youtube https://www.youtube.com/
ajouter fastoche-youtube "YouTube" youtube
renommer org.gnome.Shotwell "Photos" photos
renommer org.gnome.Nautilus "Documents" documents
renommer system-config-printer "Imprimantes" imprimante ailleurs
printf '%s\n' '[Desktop Entry]' Type=Application "Name=Réglages" Icon=fastoche-reglages \
  "Exec=\"$CONFIG/bin/fastoche-panneau\" reglages afficher reglages" >"$APPLIS/fastoche-reglages.desktop"
printf '%s\n' "$accueil" >"$CONFIG/accueil/applis.json"

while read -r partie cle valeur; do shotwell set "$partie" "$cle" "$valeur" || true
done < <(printf '%s\n' "${SHOTWELL[@]}")

# La grille « Toutes les applications » ne montre que le reste d'utile.
masquer_applis

# Un dossier ouvert depuis une autre application s'ouvre aussi dans Documents.
[[ ! -f $APPLIS/org.gnome.Nautilus.desktop ]] || xdg-mime default org.gnome.Nautilus.desktop inode/directory

# Barre et dock -----------------------------------------------------------------------

etape "Barre, dock et thème"
jq --argjson accueil "$accueil" '.dock.pinned = ($accueil | map(.id)) + ["fastoche-reglages"]' \
  "$ici/config/shell.json" >"$SHELL_JSON.tmp"
# Le modèle d'abord : fastoche-barre y ramène la barre et le dock.
cp "$SHELL_JSON.tmp" "$CONFIG/shell.json.tmp"
mv "$CONFIG/shell.json.tmp" "$CONFIG/shell.json"
mv "$SHELL_JSON.tmp" "$SHELL_JSON"

# Hyprland : deux lignes balisées dans le fichier existant.
retirer_blocs
sed -i '/require("default.hypr.omarchy")/{
i -- fastoche-debut
i dofile(os.getenv("HOME") .. "/.config/fastoche/avant.lua")
i -- fastoche-fin
}' "$HYPR"
cat >>"$HYPR" <<'FIN'
-- fastoche-debut
dofile(os.getenv("HOME") .. "/.config/fastoche/apres.lua")
-- fastoche-fin
FIN

retirer_conseils
omarchy-display-text-size "$TEXTE" >/dev/null
# Remettre le même thème ferait passer Omarchy au fond d'écran suivant.
fond=""
[[ $(cat "$THEME_ACTUEL" 2>/dev/null) != fastoche ]] || fond=$(readlink "${THEME_ACTUEL%/*}/background" || true)
omarchy-theme-set fastoche
[[ ! -f $fond ]] || omarchy-theme-bg-set "$fond"
rm -f "$HOME/.local/state/omarchy/toggles/hypr/bar-glassy.lua"

if $racine_ok; then
  etape "Logo au démarrage (une minute environ)"
  sudo "$ici/demarrage/fastoche-demarrage" poser || echo "  Logo de démarrage non posé : celui d'Omarchy reste." >&2
fi

if dans_la_session; then
  hyprctl reload >/dev/null
  problemes=$(hyprctl configerrors | sed '/^no errors$/d; /^[[:space:]]*$/d')
  [[ -z $problemes ]] || printf 'Hyprland signale :\n%s\n' "$problemes" >&2
fi

# Les fichiers doivent exister pour que la barre les surveille.
"$CONFIG/bin/fastoche-distance" fermer

etape "C'est prêt. Redémarrez l'ordinateur pour tout voir en place."
