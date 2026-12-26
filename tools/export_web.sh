#!/bin/bash
# The web build for itch.io, from nothing: build/web (to try it) and the zip to upload.
# Run: tools/export_web.sh      (GODOT=<path> for another copy of Godot)
set -euo pipefail
cd "$(dirname "$0")/.."
G="${GODOT:-$HOME/Downloads/Godot-4.7.2-standard/Godot.app/Contents/MacOS/Godot}"
ZIP=build/project-kintsugi-web.zip
LOG="$(mktemp)"

if [ ! -f export_presets.cfg ]; then
	echo "Manca export_presets.cfg: vedi docs/CONTINUARE.md, «Export web»." >&2
	exit 1
fi
if ! grep -q 'custom_html_shell="res://tools/web/shell.html"' export_presets.cfg; then
	echo 'In export_presets.cfg serve: html/custom_html_shell="res://tools/web/shell.html"' >&2
	exit 1
fi
rm -rf build/web tools/web/shell.html # made again below: a step that fails cannot leave the old one
mkdir -p build/web
touch build/.gdignore # or Godot imports what is in there
cp tools/web/manifest.webmanifest build/web/
"$G" --headless --audio-driver Dummy --path . --quit-after 600 res://tools/web/shell_images.tscn > "$LOG" 2>&1
"$G" --headless --audio-driver Dummy --path . --quit-after 600 --script res://tools/web/licenses.gd -- "$PWD/build/web/LICENZE.txt" >> "$LOG" 2>&1
"$G" --headless --audio-driver Dummy --path . --quit-after 600 res://tools/web/later_pack.tscn >> "$LOG" 2>&1
"$G" --headless --audio-driver Dummy --path . --export-release "Web" build/web/index.html > "$LOG" 2>&1
for made in tools/web/shell.html build/web/LICENZE.txt build/web/condividi.jpg build/web/icon-192.png build/web/icon-512.png build/web/index.pck build/web/later.pck; do
	if [ ! -s "$made" ]; then
		echo "Non è stato scritto: $made (log: $LOG)" >&2
		exit 1
	fi
done
if grep -E 'SCRIPT ERROR|Parse Error|^ERROR' "$LOG"; then
	echo "Export con errori: $LOG" >&2
	exit 1
fi
rm -f "$ZIP" # zip adds to an archive that exists: old files would stay in it
zip -qrj "$ZIP" build/web
du -h build/web/later.pck build/web/index.pck build/web/index.wasm "$ZIP"
