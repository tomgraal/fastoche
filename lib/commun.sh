# Partagé par installer.sh et desinstaller.sh.

CONFIG=$HOME/.config/siiimple
ETAT=$HOME/.local/state/siiimple
AVANT=$ETAT/avant
HYPR=$HOME/.config/hypr/hyprland.lua
SHELL_JSON=$HOME/.config/omarchy/shell.json
PLUGIN=$HOME/.config/omarchy/plugins/siiimple.menu
THEME=$HOME/.config/omarchy/themes/siiimple
APPLIS=$HOME/.local/share/applications
ICONES=$HOME/.local/share/icons/hicolor/scalable/apps
FONDS=$HOME/.config/omarchy/backgrounds/siiimple
THEME_ACTUEL=$HOME/.local/state/omarchy/current/theme.name
REGLES_NAVIGATEUR=(/etc/opt/chrome/policies/managed /etc/chromium/policies/managed)

# Ce que siiimple modifie, et que desinstaller.sh remet, relatif au dossier personnel.
MODIFIES=(
  .config/hypr/hyprland.lua
  .config/omarchy/shell.json
  .config/omarchy/shell.toml
  .config/foot/foot.ini
  .config/alacritty/alacritty.toml
  .config/kitty/kitty.conf
  .config/ghostty/config
  .config/mimeapps.list
  .local/share/applications
  .local/state/omarchy/toggles/hypr
)

# Réglages de Shotwell : clair comme le reste, sans son message de bienvenue, et
# les photos du dossier Images y apparaissent toutes seules.
SHOTWELL=("ui show-welcome-dialog false" "ui use-dark-theme false" "files auto-import true")
shotwell() { # shotwell <get|set> <partie> <clé> [valeur]
  gsettings "$1" "org.gnome.shotwell.preferences.$2:/org/gnome/shotwell/preferences/$2/" "${@:3}" 2>/dev/null
}

etape() { printf '\n\e[1m%s\e[0m\n' "$1"; }
erreur() { printf 'Erreur : %s\n' "$1" >&2; exit 1; }
dans_la_session() { hyprctl version >/dev/null 2>&1; }

# Une seule fois : relancer l'installation ne doit pas écraser la sauvegarde
# d'origine par un bureau déjà modifié.
sauvegarder() {
  [[ ! -d $AVANT ]] || return 0
  local travail chemin
  mkdir -p "$ETAT"
  travail=$(mktemp -d "$ETAT/avant.XXXXXX")
  for chemin in "${MODIFIES[@]}"; do
    [[ -e $HOME/$chemin ]] || continue
    mkdir -p "$travail/maison/$(dirname "$chemin")"
    cp -a "$HOME/$chemin" "$travail/maison/$chemin"
  done
  cat "$THEME_ACTUEL" >"$travail/theme" 2>/dev/null || true
  gsettings get org.gnome.desktop.interface text-scaling-factor >"$travail/texte-gtk" 2>/dev/null || true
  local partie cle
  while read -r partie cle _; do
    printf '%s %s %s\n' "$partie" "$cle" "$(shotwell get "$partie" "$cle")"
  done < <(printf '%s\n' "${SHOTWELL[@]}") >"$travail/shotwell"
  mv "$travail" "$AVANT"
}

retirer_blocs() { sed -i '/^-- siiimple-debut$/,/^-- siiimple-fin$/d' "$HYPR"; }

# Le lanceur d'origine d'une application. Après une première installation, celui
# du dossier personnel est déjà renommé : celui d'avant fait foi.
trouver_appli() {
  local dossier
  for dossier in "$AVANT/maison/.local/share/applications" /usr/local/share/applications /usr/share/applications; do
    [[ -f $dossier/$1.desktop ]] && { printf '%s\n' "$dossier/$1.desktop"; return 0; }
  done
  return 1
}

# Les applications gardées dans la grille, en plus de celles de siiimple.
VISIBLES='^(omarchy-browser|org\.gnome\.Shotwell|org\.gnome\.Nautilus|siiimple-.*|omacalc|omawrite|libreoffice-(writer|calc)|org\.gnome\.Papers|Google Maps|WhatsApp|Zoom|system-config-printer)$'

masquer_applis() {
  local fichier id
  for fichier in /usr/share/applications/*.desktop "$APPLIS"/*.desktop; do
    [[ -f $fichier ]] || continue
    id=$(basename "$fichier" .desktop)
    [[ $id =~ $VISIBLES ]] && continue
    [[ -f $APPLIS/$id.desktop ]] || cp "$fichier" "$APPLIS/$id.desktop"
    sed -i '/^NoDisplay=/d; /^\[Desktop Entry\]/a NoDisplay=true' "$APPLIS/$id.desktop"
  done
}
