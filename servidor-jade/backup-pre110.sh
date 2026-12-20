#!/bin/sh
# Copy persistent player data before the first 0.11 server starts.
set -eu
umask 077
root=${1:-/data}
src="$root/godot/app_userdata/Servidor Jade"
dst="$root/.jade-pre110"
verify() {
    test -d "$dst/data"
    test -s "$dst/SHA256SUMS"
    (cd "$dst/data" && sha256sum -c "$dst/SHA256SUMS" >/dev/null)
}
if [ -e "$dst" ]; then
    verify
    echo "JADE PRE110 BACKUP VERIFIED"
    exit 0
fi
# Fail closed if the expected old server save is absent; never start a fresh world by mistake.
test -d "$src"
test -s "$src/heroes.cfg"
tmp=$(mktemp -d "$root/.jade-pre110.tmp.XXXXXX")
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir "$tmp/data"
cp -a "$src/." "$tmp/data/"
# Reject unusual links and ensure exact source/copy equality.
test -z "$(find "$tmp/data" -type l -print -quit)"
diff -r "$src" "$tmp/data" >/dev/null
(cd "$tmp/data" && find . -type f -exec sha256sum {} + > "$tmp/SHA256SUMS")
test -s "$tmp/SHA256SUMS"
(cd "$tmp/data" && sha256sum -c "$tmp/SHA256SUMS" >/dev/null)
chmod 700 "$tmp"
mv -T "$tmp" "$dst"
trap - EXIT HUP INT TERM
verify
echo "JADE PRE110 BACKUP VERIFIED"
