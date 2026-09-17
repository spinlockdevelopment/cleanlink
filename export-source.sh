#!/bin/sh
set -eu

input=${1:?Usage: export-source.sh INPUT.shortcut OUTPUT.plist}
output=${2:?Usage: export-source.sh INPUT.shortcut OUTPUT.plist}

cp "$input" "$output"
plutil -convert xml1 "$output"
plutil -lint "$output"
