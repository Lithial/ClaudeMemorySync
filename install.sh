#!/usr/bin/env bash
set -euo pipefail

PLIST_SRC="$(cd "$(dirname "$0")" && pwd)/com.lithial.memory-sync.plist"
PLIST_DEST="$HOME/Library/LaunchAgents/com.lithial.memory-sync.plist"

chmod +x "$(dirname "$0")/sync.sh"

cp "$PLIST_SRC" "$PLIST_DEST"
launchctl load "$PLIST_DEST"

echo "Installed and loaded com.lithial.memory-sync"
echo "Verify with: launchctl list | grep memory-sync"
echo "Logs at: ~/Library/Logs/memory-sync.log"
