#!/usr/bin/env sh
# User-level OpenCode CLI + Browse setup. Idempotent, no sudo.
# Does not edit shell rc, sign in, or pair the browser extension.
set -eu

OPENCODE_BIN="$HOME/.opencode/bin/opencode"
LOCAL_BIN="$HOME/.local/bin"
OPENCODE_LINK="$LOCAL_BIN/opencode"
BROWSE_BIN="$LOCAL_BIN/browse"
OPENCODE_INSTALL_URL="https://opencode.ai/v2/install"
BROWSE_INSTALL_URL="https://opencode.ai/browse/install"

log() {
  printf '%s\n' "$*"
}

mkdir -p "$LOCAL_BIN"

if [ ! -x "$OPENCODE_BIN" ]; then
  log "installing OpenCode CLI to $HOME/.opencode/bin"
  curl -fsSL --max-time 120 "$OPENCODE_INSTALL_URL" | bash -s -- --no-modify-path
fi

if [ ! -x "$OPENCODE_BIN" ]; then
  log "OpenCode CLI install did not produce $OPENCODE_BIN"
  exit 1
fi

ln -sfn "$OPENCODE_BIN" "$OPENCODE_LINK"
log "linked $OPENCODE_LINK -> $OPENCODE_BIN"

if [ ! -x "$BROWSE_BIN" ]; then
  log "installing OpenCode Browse to $BROWSE_BIN"
  curl -fsSL --max-time 120 "$BROWSE_INSTALL_URL" | bash -s -- --no-setup --no-modify-path
fi

if [ ! -x "$BROWSE_BIN" ]; then
  log "Browse install did not produce $BROWSE_BIN"
  exit 1
fi

log "browse is at $BROWSE_BIN"
exit 0
