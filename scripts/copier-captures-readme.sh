#!/bin/sh
# Copies réduites des captures brutes (fastlane/screenshots/) pour le README
# (screenshots/) et le site (docs/img/). Les captures brutes ne sont jamais
# modifiées : sips écrit dans un nouveau fichier.
set -eu

RACINE=$(cd "$(dirname "$0")/.." && pwd)
SRC="$RACINE/fastlane/screenshots"
IPHONE="iPhone 18 Pro Max"
IPAD="iPad Pro 13-inch (M5)"
SCENES="01_Calage 02_Horizontal 03_Dimensions 04_Calibration 05_Sombre"

reduire() { # source destination largeur
  [ -f "$1" ] || { echo "Capture manquante : $1" >&2; exit 1; }
  mkdir -p "$(dirname "$2")"
  sips --resampleWidth "$3" "$1" --out "$2" >/dev/null
}

# README : iphone-1 … iphone-5 (français), ipad-1 (calage), ipad-2 (sombre).
n=1
for scene in $SCENES; do
  reduire "$SRC/fr-FR/$IPHONE-$scene.png" "$RACINE/screenshots/iphone-$n.png" 600
  n=$((n + 1))
done
reduire "$SRC/fr-FR/$IPAD-01_Calage.png" "$RACINE/screenshots/ipad-1.png" 600
reduire "$SRC/fr-FR/$IPAD-05_Sombre.png" "$RACINE/screenshots/ipad-2.png" 600

# Site : trois captures par langue.
n=1
for scene in 01_Calage 02_Horizontal 03_Dimensions; do
  reduire "$SRC/fr-FR/$IPHONE-$scene.png" "$RACINE/docs/img/iphone-$n.png" 600
  reduire "$SRC/en-US/$IPHONE-$scene.png" "$RACINE/docs/img/en/iphone-$n.png" 600
  n=$((n + 1))
done

echo "Copies écrites dans screenshots/ et docs/img/."
