#!/usr/bin/env bash
# Uninstaller for the Claude ↔ Cursor MCP bidirectional sync.
set -euo pipefail

LABEL="com.user.mcp-sync"
BIN_PATH="$HOME/.local/bin/mcp-sync"
PLIST_PATH="$HOME/Library/LaunchAgents/$LABEL.plist"

if [[ -f "$PLIST_PATH" ]]; then
    echo "→ Unloading launchd agent"
    launchctl unload "$PLIST_PATH" 2>/dev/null || true
    rm -f "$PLIST_PATH"
fi

if [[ -f "$BIN_PATH" ]]; then
    echo "→ Removing $BIN_PATH"
    rm -f "$BIN_PATH"
fi

echo "Uninstalled. Your ~/.claude.json and ~/.cursor/mcp.json are untouched."
