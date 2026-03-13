# memory-sync

A macOS background daemon that keeps Claude Code's per-project memory directories in sync across machines via git.

## How it works

Claude Code writes AI memory files to `~/.claude/projects/*/memory/`. If a memory directory is a git repo, this tool periodically fetches from its remote and pulls any new commits. It runs every 5 minutes via `launchd` and starts automatically at login.

Only memory directories that are already git repos with a configured remote are touched — everything else is ignored. Sync is skipped entirely if Claude Code is not running.

## Requirements

- macOS (uses `launchd`)
- Git
- SSH key loaded in the SSH agent at login time (see [SSH agent note](#ssh-agent-note) below)

## Setup

### 1. Make a memory directory a git repo

```bash
cd ~/.claude/projects/<project-name>/memory
git init
git remote add origin git@github.com:<you>/<repo>.git
git add . && git commit -m "init"
git push -u origin main
```

### 2. Install the daemon

```bash
bash install.sh
```

This copies the plist to `~/Library/LaunchAgents/`, loads it, and runs it immediately.

Verify it loaded:

```bash
launchctl list | grep memory-sync
```

Check the log:

```bash
tail -f ~/Library/Logs/memory-sync.log
```

### 3. Uninstall

```bash
bash uninstall.sh
```

## Files

| File | Purpose |
|------|---------|
| `sync.sh` | Core sync logic — scans memory dirs, fetches, pulls if behind |
| `com.lithial.memory-sync.plist` | launchd agent descriptor (5-minute interval, run at load) |
| `install.sh` | Copies plist to LaunchAgents and loads it |
| `uninstall.sh` | Unloads plist and removes it from LaunchAgents |

## Logs

Output is written to `~/Library/Logs/memory-sync.log`. Example:

```
[2026-03-13 10:00:01] Checking /Users/lithial/.claude/projects/-Users-lithial-coding-circles-frontend/memory/
[2026-03-13 10:00:02]   2 new commit(s) — pulling
[2026-03-13 10:00:02]   pull succeeded
```

## SSH agent note

`launchd` runs in a minimal environment — it does not inherit your terminal's SSH agent socket. If no agent is available, `sync.sh` exits cleanly with a log message rather than erroring.

**To make SSH available to launchd**, the simplest approach is a passphraseless deploy key:

```bash
ssh-keygen -t ed25519 -f ~/.ssh/claude_memory_deploy -N ""
# Add ~/.ssh/claude_memory_deploy.pub as a deploy key on the GitHub repo
```

Then configure SSH to use it for that host in `~/.ssh/config`:

```
Host github.com
    IdentityFile ~/.ssh/claude_memory_deploy
    AddKeysToAgent yes
```

Alternatively, configure your login session to load the SSH agent via `~/.zprofile`.

## Multi-machine workflow

This tool only pulls — it does not push. To propagate memory written on this machine to others, commit and push from the memory directory:

```bash
cd ~/.claude/projects/<project>/memory
git add . && git commit -m "update memory" && git push
```

The other machine's daemon will pick it up within 5 minutes.
