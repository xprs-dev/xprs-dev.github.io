#!/bin/sh
# XPRS in Termux (Android): chat, e-mail and games on a station, in a terminal.
#
#     curl -fsSL https://xprs.dev/termux/install.sh | sh
#
# It fetches one package (2.4 MB), checks its sha256 and installs it with
# dpkg. It updates itself from then on. To remove it: dpkg -r xprs
set -eu

FILE=xprs-1.17.33-4-termux-arm64.deb
SUM=0239ef37ff5ff41a59c62e994b0087e12ea958940ac936531b3fdc0834a555c4
BASE=${XPRS_TERMUX_BASE:-https://xprs.dev/termux}

err() { printf 'xprs install: %s\n' "$*" >&2; exit 1; }

# In a function, so that a download cut in the middle runs nothing.
main() {
  case "${PREFIX:-}" in
    */com.termux/files/usr) ;;
    *) err "this installer is for Termux on Android. For other systems see https://xprs.dev" ;;
  esac
  command -v dpkg >/dev/null 2>&1 || err "dpkg was not found; this needs Termux with apt packages"
  arch=$(dpkg --print-architecture)
  [ "$arch" = aarch64 ] ||
    err "there is only a version for 64-bit ARM (aarch64); this Termux is $arch"

  tmp=$(mktemp -d "${TMPDIR:-$PREFIX/tmp}/xprs.XXXXXX")
  trap 'rm -rf "$tmp"' EXIT HUP INT TERM
  echo "Downloading XPRS..."
  curl -fsSL --retry 3 -o "$tmp/$FILE" "$BASE/$FILE" ||
    err "the download failed; check the connection and try again"
  echo "$SUM  $tmp/$FILE" | sha256sum -c - >/dev/null 2>&1 ||
    err "the file did not arrive complete; nothing was installed. Try again"
  dpkg -i "$tmp/$FILE" </dev/null || err "dpkg could not install the package"

  cat <<'EOF'

XPRS is installed. Start it with:

  xprs xprs.chat     new here: choose a name and look around
  xprs CALLSIGN      log in with your callsign
  xprs --help        everything else
EOF
}

main "$@"
