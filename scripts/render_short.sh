#!/usr/bin/env bash
set -euo pipefail

project_dir="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"
godot_bin="${GODOT_BIN:-$(command -v godot || true)}"
output_dir="$project_dir/renders"
avi="$output_dir/creatorforge-short.avi"
mp4="$output_dir/creatorforge-short.mp4"

[[ -n "$godot_bin" ]] || { echo "Instala Godot o define GODOT_BIN."; exit 1; }
mkdir -p "$output_dir"
"$godot_bin" --path "$project_dir" --scene res://render.tscn \
  --resolution 720x1280 --write-movie "$avi" --fixed-fps 30

if command -v ffmpeg >/dev/null; then
  ffmpeg -y -i "$avi" -c:v libx264 -pix_fmt yuv420p -movflags +faststart "$mp4"
  echo "Video MP4: $mp4"
else
  echo "Video AVI: $avi (instala FFmpeg para convertirlo a MP4)"
fi
