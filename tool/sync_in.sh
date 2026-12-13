#!/bin/sh
# xprs.dev/in/: refresh the portal page, its logo font and Reticulum for the
# browser from the sibling repos (portal/dist, portal/page/logo-font.css,
# reticulum-dart/build/rns.js). The portal page is
# the same file every station serves: never edit in/portal.html by hand.
set -e
HERE="$(cd "$(dirname "$0")/.." && pwd)"
cp "$HERE/../portal/dist/chat_page.html" "$HERE/in/portal.html"
# The map's libraries the portal loads (XPRS_REMOTE.lib): the portal's own
# pinned copies (portal page/lib/lib.json), the same bytes a station serves
# at /lib/, so the installed app asks no CDN.
mkdir -p "$HERE/in/lib"
for f in "$HERE"/../portal/dist/lib/*; do
  case "$f" in *.json) ;; *) cp "$f" "$HERE/in/lib/" ;; esac
done
# Never an older build over the one published: reticulum-dart/build/ is only
# as new as the last time it was built there.
if [ "$HERE/../reticulum-dart/build/rns.js" -nt "$HERE/in/rns.js" ]; then
  cp "$HERE/../reticulum-dart/build/rns.js" "$HERE/in/rns.js"
else
  echo "in/rns.js kept: reticulum-dart/build/rns.js is not newer" >&2
fi
# The page's one packet codec (XPRS.md 4), the same file the portal is built
# with: in/shell.js reads a station's proof with it before the portal loads.
cp "$HERE/../portal/page/xprs_packet.js" "$HERE/in/xprs_packet.js"
# The logo font the looking page (404.html) shares with the portal.
cp "$HERE/../portal/page/logo-font.css" "$HERE/in/logo-font.css"
# xprs.dev/in/ is the visitor's own portal: the same looking page as
# /in/<callsign> (404.html), which hands the address to in/shell.js.
cp "$HERE/404.html" "$HERE/in/index.html"
# The app's files and the hash of each (in/sw.js keeps them on the device and
# fetches only one whose hash changed). The map's libraries in in/lib/ come
# from the portal (above). Not listed: sw.js, the manifest and the
# icons, which the browser fetches itself, and this list.
(
  cd "$HERE"
  printf '{"files":{'
  sep=''
  for f in favicon.svg in/index.html in/shell.js in/xprs_packet.js in/rns.js in/portal.html \
           in/logo-font.css in/gateways.json in/lib/*; do
    printf '%s\n"/%s":"%s"' "$sep" "$f" "$(sha256sum "$f" | cut -d' ' -f1)"
    sep=','
  done
  printf '\n}}\n'
) > "$HERE/in/version.json"
ls -l "$HERE/in/portal.html" "$HERE/in/rns.js" "$HERE/in/index.html" "$HERE/in/version.json"
