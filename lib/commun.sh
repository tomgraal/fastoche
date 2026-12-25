# Partagé par installer.sh et desinstaller.sh.

CONFIG=$HOME/.config/fastoche
ETAT=$HOME/.local/state/fastoche
AVANT=$ETAT/avant
HYPR=$HOME/.config/hypr/hyprland.lua
SHELL_JSON=$HOME/.config/omarchy/shell.json
PLUGIN=$HOME/.config/omarchy/plugins/fastoche.menu
THEME=$HOME/.config/omarchy/themes/fastoche
APPLIS=$HOME/.local/share/applications
ICONES=$HOME/.local/share/icons/hicolor/scalable/apps
FONDS=$HOME/.config/omarchy/backgrounds/fastoche
THEME_ACTUEL=$HOME/.local/state/omarchy/current/theme.name
REGLES_NAVIGATEUR=(/etc/opt/chrome/policies/managed /etc/chromium/policies/managed)

# Ce que fastoche modifie, et que desinstaller.sh remet, relatif au dossier personnel.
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
  .config/user-dirs.dirs
  .config/user-dirs.locale
  .config/gtk-3.0/bookmarks
  .hidden
  .local/state/omarchy/toggles/hypr
)

# Réglages de Shotwell : clair comme le reste, sans son message de bienvenue, et
# les photos du dossier Images y apparaissent toutes seules.
SHOTWELL=("ui show-welcome-dialog false" "ui use-dark-theme false" "files auto-import true")
shotwell() { # shotwell <get|set> <partie> <clé> [valeur]
  gsettings "$1" "org.gnome.shotwell.preferences.$2:/org/gnome/shotwell/preferences/$2/" "${@:3}" 2>/dev/null
}

etape() {
  # Six lignes d'avance : sans quoi le dock, juste posé, cache le bas du terminal.
  [[ ! -t 1 ]] || printf '\n\n\n\n\n\n\e[6A'
  printf '\n\e[1m%s\e[0m\n' "$1"
}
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

# Omarchy nomme les dossiers personnels en anglais, quelle que soit la langue.
DOSSIERS=("DOWNLOAD Downloads Téléchargements" "MUSIC Music Musique" "PICTURES Pictures Images" "VIDEOS Videos Vidéos")
favori() { printf 'file://%s/%s' "$HOME" "$(jq -rn --arg d "$1" '$d | @uri')"; }

# Donne leur nom français aux dossiers restés à leur nom d'origine.
franciser_dossiers() {
  local cle anglais francais favoris=$HOME/.config/gtk-3.0/bookmarks
  while read -r cle anglais francais; do
    [[ -d $HOME/$anglais && ! -L $HOME/$anglais && ! -e $HOME/$francais && $(xdg-user-dir "$cle") == "$HOME/$anglais" ]] || continue
    mv "$HOME/$anglais" "$HOME/$francais"
    xdg-user-dirs-update --set "$cle" "$HOME/$francais"
    printf '%s %s\n' "$anglais" "$francais" >>"$AVANT/dossiers"
    [[ ! -f $favoris ]] || sed -i "s|^$(favori "$anglais")\b.*|$(favori "$francais")|" "$favoris"
  done < <(printf '%s\n' "${DOSSIERS[@]}")
  printf 'fr_FR\n' >"$HOME/.config/user-dirs.locale"
  [[ ! -f $favoris ]] || sed -i "\|^$(favori Projects)\\b|d" "$favoris"
  # Les dossiers d'un développeur, et celui-ci : gardés, mais hors de la vue.
  xdg-user-dirs-update --set PROJECTS "$HOME" 2>/dev/null || true
  for anglais in Projects Work fastoche; do
    grep -qxF "$anglais" "$HOME/.hidden" 2>/dev/null || printf '%s\n' "$anglais" >>"$HOME/.hidden"
  done
}

# Les conseils d'accueil d'Omarchy (raccourcis, thèmes, agent) restent affichés
# jusqu'à ce qu'on clique dessus, et ne parlent pas à vos parents.
retirer_conseils() {
  local conseil
  for conseil in agent-setup-invitation fingerprint-setup-invitation; do omarchy-done mark "$conseil" 2>/dev/null || true; done
  for conseil in theme keybindings agent fingerprint; do
    omarchy-notification-dismiss "$(omarchy-i18n "firstRun.${conseil}Title")" >/dev/null 2>&1 || true
  done
}

# Tailscale, présent mais relié à rien tant que personne ne s'y connecte.
poser_tailscale() {
  omarchy-pkg-add openssh gliff tailscale
  systemctl is-enabled --quiet tailscaled.service 2>/dev/null || { mkdir -p "$ETAT"; touch "$ETAT/tailscale"; }
  sudo systemctl enable --now tailscaled.service
}

retirer_blocs() { sed -i '/^-- fastoche-debut$/,/^-- fastoche-fin$/d' "$HYPR"; }

# Le lanceur d'origine d'une application. Après une première installation, celui
# du dossier personnel est déjà renommé : celui d'avant fait foi.
trouver_appli() {
  local dossier
  for dossier in "$AVANT/maison/.local/share/applications" /usr/local/share/applications /usr/share/applications; do
    [[ -f $dossier/$1.desktop ]] && { printf '%s\n' "$dossier/$1.desktop"; return 0; }
  done
  return 1
}

# Les applications gardées dans la grille, en plus de celles de fastoche.
VISIBLES='^(omarchy-browser|org\.gnome\.Shotwell|org\.gnome\.Nautilus|fastoche-.*|omacalc|omawrite|libreoffice-(writer|calc)|org\.gnome\.Papers|Google Maps|WhatsApp|Zoom|system-config-printer)$'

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
