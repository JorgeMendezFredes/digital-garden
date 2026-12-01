#!/usr/bin/env bash
set -euo pipefail

VAULT="$HOME/Dropbox/Obsidian_BKP/Vault_Web"
REPO="$HOME/Github/digital-garden"
CONTENT="$REPO/content"

rsync -av --delete --prune-empty-dirs \
  --exclude ".obsidian/" \
  --exclude "_private/" \
  --exclude "_drafts/" \
  --exclude "Templates/" \
  --exclude ".DS_Store" \
  --exclude "Thumbs.db" \
  "$VAULT"/ "$CONTENT"/
