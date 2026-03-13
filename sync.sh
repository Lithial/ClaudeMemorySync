#!/usr/bin/env bash
set -euo pipefail

LOG="$HOME/Library/Logs/memory-sync.log"
TIMESTAMP=$(date '+%Y-%m-%d %H:%M:%S')

log() {
    echo "[$TIMESTAMP] $*" >> "$LOG"
}

# Only run while Claude Code is active
if ! pgrep -x "claude" > /dev/null; then
    exit 0
fi

# Check SSH agent is available
if ! ssh-add -l &>/dev/null; then
    log "SSH agent not available or no keys loaded — skipping"
    exit 0
fi

MEMORY_DIRS=$(ls -d "$HOME/.claude/projects"/*/memory/ 2>/dev/null || true)

if [[ -z "$MEMORY_DIRS" ]]; then
    log "No memory directories found"
    exit 0
fi

for DIR in $MEMORY_DIRS; do
    if [[ ! -d "$DIR/.git" ]]; then
        continue
    fi

    log "Checking $DIR"

    if ! git -C "$DIR" fetch --quiet 2>> "$LOG"; then
        log "  fetch failed for $DIR"
        continue
    fi

    BEHIND=$(git -C "$DIR" rev-list HEAD..FETCH_HEAD --count 2>/dev/null || echo 0)

    if [[ "$BEHIND" -gt 0 ]]; then
        log "  $BEHIND new commit(s) — pulling"
        if git -C "$DIR" pull --ff-only --quiet 2>> "$LOG"; then
            log "  pull succeeded"
        else
            log "  pull failed (not fast-forward?)"
        fi
    else
        log "  already up to date"
    fi
done
