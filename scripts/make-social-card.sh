#!/bin/bash
# Renders scripts/social-card.html to docs/images/social-card.png (1200x630) with headless Chrome.
set -euo pipefail
cd "$(dirname "$0")/.."
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
"$CHROME" --headless --disable-gpu --hide-scrollbars --force-device-scale-factor=1 \
  --window-size=1200,630 --virtual-time-budget=8000 \
  --screenshot="$PWD/docs/images/social-card.png" "file://$PWD/scripts/social-card.html"
echo "Wrote docs/images/social-card.png"
