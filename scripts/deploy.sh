#!/usr/bin/env bash
set -euo pipefail
REPO="$HOME/Github/digital-garden"

"$REPO/scripts/sync_content.sh"

cd "$REPO"
npx quartz build
npx quartz sync --no-pull
