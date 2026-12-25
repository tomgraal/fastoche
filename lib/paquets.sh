# Partagé par essayer et machine-virtuelle : des paquets extraits dans un dossier
# à part, sans rien installer sur l'ordinateur.

CACHE=${XDG_CACHE_HOME:-$HOME/.cache}/fastoche

# extraire <dossier> <paquets...> : une seule fois, dépendances manquantes comprises.
extraire() {
  local dossier=$1 tmp url f; shift
  [[ ! -f $dossier/.complet ]] || return 0
  echo "Première fois : téléchargement de $* (rien n'est installé)…"
  tmp=$(mktemp -d)
  mkdir -p "$dossier"
  while read -r url; do
    f=$tmp/${url##*/}
    if [[ $url == file://* ]]; then
      # Déjà dans le cache de pacman, qui l'a vérifié.
      f=${url#file://}
    else
      curl -sfL -o "$f" "$url" && curl -sfL -o "$f.sig" "$url.sig" || { rm -rf -- "$tmp"; echo "Téléchargement impossible : ${url##*/}" >&2; return 1; }
      gpgv --keyring /etc/pacman.d/gnupg/pubring.gpg "$f.sig" "$f" 2>/dev/null ||
        { rm -rf -- "$tmp"; echo "Signature refusée : ${f##*/}" >&2; return 1; }
    fi
    bsdtar -xf "$f" -C "$dossier"
  done < <(pacman -Sp "$@" --print-format '%l')
  rm -rf -- "$tmp"
  touch "$dossier/.complet"
}
