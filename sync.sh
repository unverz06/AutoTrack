#!/usr/bin/env bash
# Synchronise l'addon vers les dossiers AddOns de WoW (WSL -> Windows).
# Usage: ./sync.sh [--watch]
set -euo pipefail

ADDON_NAME="AutoTrack"
SRC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WOW_ROOT="/mnt/c/Program Files (x86)/World of Warcraft"
TARGETS=(
  "$WOW_ROOT/_forever_/Interface/AddOns"
  "$WOW_ROOT/_retail_/Interface/AddOns"
)

sync_all() {
  for addons_dir in "${TARGETS[@]}"; do
    if [[ ! -d "$addons_dir" ]]; then
      echo "Ignoré (introuvable): $addons_dir"
      continue
    fi
    # -rt: pas de perms/owner Linux sur NTFS ; --delete: miroir exact
    rsync -rt --delete --delete-excluded \
      --exclude='.git/' --exclude='.github/' --exclude='.vscode/' --exclude='.other/' \
      --exclude='.gitignore' --exclude='*.sh' --exclude='*.code-workspace' \
      --exclude='specs/' --exclude='.specify/' --exclude='old-exemple/' \
      --exclude='old-main.lua' --exclude='README.md' --exclude='CHANGELOG.md' \
      "$SRC_DIR/" "$addons_dir/$ADDON_NAME/"
    echo "Synchronisé -> $addons_dir/$ADDON_NAME"
  done
}

sync_all

if [[ "${1:-}" == "--watch" ]]; then
  if ! command -v inotifywait >/dev/null; then
    echo "inotifywait manquant: sudo apt install inotify-tools" >&2
    exit 1
  fi
  echo "Surveillance des changements (Ctrl+C pour quitter)..."
  while inotifywait -qr -e modify,create,delete,move \
      --exclude '(\.git/|\.swp$|~$)' "$SRC_DIR"; do
    sync_all
  done
fi
