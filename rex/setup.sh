#!/usr/bin/env sh
# User-level Rex setup. Idempotent, no sudo.
# Links the Rex Server CLI as ~/.local/bin/rexctl (not `rex`, which can
# resolve to Rex.app on a case-insensitive filesystem and hang).
set -eu

REX_DOWNLOAD_URL="https://superlogical.com/rex"
REX_APP="/Applications/Rex.app"
REX_CLI="$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
REXCTL="$HOME/.local/bin/rexctl"

log() {
  printf '%s\n' "$*"
}

if [ ! -d "$REX_APP" ]; then
  log "Rex.app is not installed. Download it from $REX_DOWNLOAD_URL"
  exit 0
fi

if [ ! -x "$REX_CLI" ]; then
  log "Rex.app is installed, but the Rex Server CLI is not available yet."
  log "Open the Rex app once so it can start the server, then re-run this script."
  log "Expected CLI: $REX_CLI"
  log "Download (if needed): $REX_DOWNLOAD_URL"
  exit 0
fi

mkdir -p "$HOME/.local/bin"
ln -sfn "$REX_CLI" "$REXCTL"
log "linked $REXCTL -> $REX_CLI"

# skill setup can prompt; keep it non-interactive and bounded.
run_skill_setup() {
  if command -v timeout >/dev/null 2>&1; then
    timeout 25 "$REX_CLI" skill setup </dev/null
    return $?
  fi
  "$REX_CLI" skill setup </dev/null &
  pid=$!
  n=0
  while [ "$n" -lt 25 ] && kill -0 "$pid" 2>/dev/null; do
    sleep 1
    n=$((n + 1))
  done
  if kill -0 "$pid" 2>/dev/null; then
    kill "$pid" 2>/dev/null || true
    wait "$pid" 2>/dev/null || true
    log "rex skill setup timed out; the Rex server may not be running. Open the Rex app and re-run."
    return 1
  fi
  wait "$pid"
}

if run_skill_setup; then
  log "rex skill setup finished"
else
  log "rex skill setup did not complete; will retry on the next sync"
fi

# skill setup writes a hook that calls bare `rex`. Point it at rexctl.
settings="$HOME/.claude/settings.json"
if [ -f "$settings" ]; then
  tmp="$settings.dots-tmp"
  # Only rewrite the known generated hook invocation, nothing else.
  sed "s|/bin/sh -c 'rex __internal|/bin/sh -c '\$HOME/.local/bin/rexctl __internal|g; s|'rex __internal|'\$HOME/.local/bin/rexctl __internal|g" "$settings" > "$tmp"
  if ! cmp -s "$settings" "$tmp"; then
    mv "$tmp" "$settings"
    log "updated Claude Rex hook in $settings to use rexctl"
  else
    rm -f "$tmp"
  fi
fi

exit 0
