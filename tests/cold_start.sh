#!/bin/sh
set -eu
project=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
godot=${GODOT_BIN:-godot}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT HUP INT TERM
mkdir "$tmp/project" "$tmp/data" "$tmp/cache" "$tmp/config"
cp "$project/project.godot" "$project/main.tscn" "$project/icon.svg" "$tmp/project/"
cp -R "$project/scripts" "$tmp/project/scripts"
set +e
XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" timeout 30s "$godot" --headless --path "$tmp/project" --quit-after 4 > "$tmp/start.log" 2>&1
status=$?
set -e
cat "$tmp/start.log"
[ "$status" -eq 0 ] && ! grep -Eq 'SCRIPT ERROR|(^| )ERROR:' "$tmp/start.log"
