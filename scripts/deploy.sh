#!/usr/bin/env bash
set -euo pipefail

# Syncs /opt/jim-openclaw config & workspace into ~/.openclaw and restarts systemd.

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OPENCLAW_HOME="${OPENCLAW_HOME:-$HOME/.openclaw}"
ENV_FILE="$REPO_DIR/.env"
CONFIG_SRC="$REPO_DIR/config/openclaw.json"
CONFIG_DST="$OPENCLAW_HOME/openclaw.json"
WORKSPACE_SRC="$REPO_DIR/workspace"
WORKSPACE_DST="$OPENCLAW_HOME/workspace"
LOGS_DIR="$REPO_DIR/logs"

if [[ ! -f "$ENV_FILE" ]]; then
  echo "ERROR: Missing $ENV_FILE. Copy .env.example to .env and fill in values first." >&2
  exit 1
fi

# Load environment variables
set -a
# shellcheck disable=SC1090
source "$ENV_FILE"
set +a

OPENCLAW_SERVICE="${OPENCLAW_SERVICE:-openclaw-gateway}"

mkdir -p "$OPENCLAW_HOME" "$LOGS_DIR"

# 1. Symlink workspace/ -> ~/.openclaw/workspace
if [[ -L "$WORKSPACE_DST" ]]; then
  current_target="$(readlink "$WORKSPACE_DST")"
  if [[ "$current_target" != "$WORKSPACE_SRC" ]]; then
    ln -sfn "$WORKSPACE_SRC" "$WORKSPACE_DST"
    echo "Updated workspace symlink: $WORKSPACE_DST -> $WORKSPACE_SRC"
  fi
elif [[ -e "$WORKSPACE_DST" ]]; then
  backup="${WORKSPACE_DST}.bak.$(date +%Y%m%d%H%M%S)"
  mv "$WORKSPACE_DST" "$backup"
  ln -s "$WORKSPACE_SRC" "$WORKSPACE_DST"
  echo "Backed up existing workspace to $backup and symlinked $WORKSPACE_DST -> $WORKSPACE_SRC"
else
  ln -s "$WORKSPACE_SRC" "$WORKSPACE_DST"
  echo "Created workspace symlink: $WORKSPACE_DST -> $WORKSPACE_SRC"
fi

# 2. Render & sync config/openclaw.json -> ~/.openclaw/openclaw.json
if command -v envsubst >/dev/null 2>&1; then
  envsubst < "$CONFIG_SRC" > "$CONFIG_DST"
else
  echo "WARN: envsubst not found; copying $CONFIG_SRC directly to $CONFIG_DST" >&2
  cp "$CONFIG_SRC" "$CONFIG_DST"
fi
chmod 600 "$CONFIG_DST"
echo "Synced config to $CONFIG_DST"

# 3. Restart systemd service (supports user or system service)
if command -v systemctl >/dev/null 2>&1; then
  if systemctl --user list-unit-files "${OPENCLAW_SERVICE}.service" >/dev/null 2>&1; then
    systemctl --user restart "${OPENCLAW_SERVICE}.service"
    systemctl --user status "${OPENCLAW_SERVICE}.service" --no-pager -l
  else
    sudo systemctl restart "${OPENCLAW_SERVICE}.service"
    sudo systemctl status "${OPENCLAW_SERVICE}.service" --no-pager -l
  fi
else
  echo "WARN: systemctl not available on this host; skipping service restart." >&2
fi

echo "Deploy complete."

