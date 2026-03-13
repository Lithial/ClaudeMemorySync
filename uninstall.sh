#!/usr/bin/env bash
set -euo pipefail

PLIST_DEST="$HOME/Library/LaunchAgents/com.lithial.memory-sync.plist"

if [[ -f "$PLIST_DEST" ]]; then
    launchctl unload "$PLIST_DEST"
    rm "$PLIST_DEST"
    echo "Unloaded and removed com.lithial.memory-sync"
else
    echo "Not installed — $PLIST_DEST not found"
fi
