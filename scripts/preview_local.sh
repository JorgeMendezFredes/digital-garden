#!/usr/bin/env bash
set -euo pipefail
REPO="$HOME/Github/digital-garden"

"$REPO/scripts/sync_content.sh"

cd "$REPO"
npx quartz build --serve --port 8080
