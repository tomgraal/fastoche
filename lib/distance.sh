# L'aide à distance, partagée par bin/fastoche-distance (chez eux) et aider.sh (chez vous).
#
# dumbpipe relie les deux ordinateurs à travers les box, sans compte : une adresse
# est une clé publique, et seul celui qui a la clé secrète peut y répondre. Le
# contenu est chiffré d'un bout à l'autre.

OUTILS=$HOME/.local/share/fastoche
DUMBPIPE_VERSION=0.40.4

# Met dumbpipe en place : absent des dépôts d'Omarchy, il est pris chez son auteur,
# dans une version précise dont l'empreinte est vérifiée. Renseigne DUMBPIPE.
poser_dumbpipe() {
  DUMBPIPE=$(command -v dumbpipe) && return
  DUMBPIPE=$OUTILS/dumbpipe-$DUMBPIPE_VERSION
  [[ ! -x $DUMBPIPE ]] || return 0
  local archive travail empreinte
  case $(uname -m) in
    x86_64) archive=linux-x86_64 empreinte=579cca9f0a52fe5ffff4e5872afa70c5d7c35f9400e271d5fdfc2f2eb0799d46 ;;
    aarch64) archive=linux-aarch64 empreinte=71da64f13fec9f429626ea42df36d91fbed3b3b8e8dedd4038f41661d0eed9d7 ;;
    *) return 1 ;;
  esac
  mkdir -p "$OUTILS"
  travail=$(mktemp -d "$OUTILS/travail.XXXXXX") || return 1
  curl -fsSL --retry 3 --max-time 120 -o "$travail/a.tar.gz" \
    "https://github.com/n0-computer/dumbpipe/releases/download/v$DUMBPIPE_VERSION/dumbpipe-v$DUMBPIPE_VERSION-$archive.tar.gz" &&
    sha256sum --quiet -c <<<"$empreinte  $travail/a.tar.gz" >/dev/null 2>&1 &&
    tar -xzf "$travail/a.tar.gz" -C "$travail" ./dumbpipe &&
    chmod 755 "$travail/dumbpipe" && mv "$travail/dumbpipe" "$DUMBPIPE"
  local code=$?
  rm -rf -- "$travail"
  return "$code"
}

octets() { printf "$(sed 's/../\\x&/g' <<<"$1")"; }
hexa() { od -An -v -tx1 | tr -d ' \n'; }

# identifiant <secret> : la clé publique, donc l'adresse, d'une clé secrète.
identifiant() {
  octets "302e020100300506032b657004220420$1" | openssl pkey -inform DER -pubout -outform DER | tail -c 32 | hexa
}
# ticket <identifiant> : la forme que dumbpipe attend.
ticket() { printf 'endpoint%s' "$(octets "00${1}00" | base32 -w0 | tr -d = | tr A-Z a-z)"; }

# Du code de douze chiffres sortent une adresse provisoire (SECRET) et de quoi
# prouver qu'on le connaît (PREUVE). Le calcul est lent exprès : essayer tous les
# codes pendant le quart d'heure où l'un d'eux est valable est hors de portée.
deriver() {
  local cle
  cle=$(openssl kdf -keylen 64 -kdfopt "pass:$1" -kdfopt salt:fastoche-code-1 \
    -kdfopt iter:3 -kdfopt memcost:65536 -kdfopt lanes:1 ARGON2ID | tr -d ':\n' | tr A-F a-f)
  [[ $cle =~ ^[0-9a-f]{128}$ ]] || return 1
  SECRET=${cle:0:64} PREUVE=${cle:64}
}
signer() { openssl dgst -sha256 -mac hmac -macopt "hexkey:$PREUVE" -r <<<"$1" | cut -d' ' -f1; }
