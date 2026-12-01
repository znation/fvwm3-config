#!/bin/sh
# Installs the fvwm3 configuration into ~/.fvwm (fvwm3's default FVWM_USERDIR;
# fvwm3 reads ~/.fvwm/config at startup).
set -eu

src=$(cd "$(dirname "$0")" && pwd)
dest="$HOME/.fvwm"

mkdir -p "$dest/bin" "$dest/icons/72" "$dest/icons/36"
cp -f "$src/fvwm3rc" "$dest/config"
cp -f "$src/Xresources" "$dest/"
cp -f "$src"/bin/* "$dest/bin/"
cp -f "$src"/icons/72/*.png "$dest/icons/72/"
cp -f "$src"/icons/36/*.png "$dest/icons/36/"

echo "Installed to $dest."
echo "Log out and pick 'FVWM3' in SDDM's session menu; SDDM then remembers it as the default."
