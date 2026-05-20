#!/usr/bin/env bash
# Installer for the Claude ↔ Cursor MCP bidirectional sync.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LABEL="com.user.mcp-sync"
BIN_DIR="$HOME/.local/bin"
BIN_PATH="$BIN_DIR/mcp-sync"
PLIST_DIR="$HOME/Library/LaunchAgents"
PLIST_PATH="$PLIST_DIR/$LABEL.plist"
LOG_DIR="$HOME/Library/Logs"
CURSOR_USER_DIR="$HOME/Library/Application Support/Cursor/User"
CURSOR_KEYBINDINGS="$CURSOR_USER_DIR/keybindings.json"

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "Error: this installer only supports macOS (uses launchd)." >&2
    exit 1
fi

echo "→ Installing mcp-sync script to $BIN_PATH"
mkdir -p "$BIN_DIR" "$PLIST_DIR" "$LOG_DIR"
install -m 0755 "$SCRIPT_DIR/mcp-sync" "$BIN_PATH"

echo "→ Rendering launchd plist to $PLIST_PATH"
sed "s|__HOME__|$HOME|g" "$SCRIPT_DIR/com.user.mcp-sync.plist.template" > "$PLIST_PATH"

echo "→ Installing Cursor keybindings to $CURSOR_KEYBINDINGS"
mkdir -p "$CURSOR_USER_DIR"
if [[ -f "$CURSOR_KEYBINDINGS" ]] && ! cmp -s "$SCRIPT_DIR/configs/cursor-keybindings.json" "$CURSOR_KEYBINDINGS"; then
    BACKUP="$CURSOR_KEYBINDINGS.bak.$(date +%Y%m%d%H%M%S)"
    echo "  existing file differs — backing up to $BACKUP"
    cp -p "$CURSOR_KEYBINDINGS" "$BACKUP"
fi
install -m 0644 "$SCRIPT_DIR/configs/cursor-keybindings.json" "$CURSOR_KEYBINDINGS"

echo "→ (Re)loading launchd agent"
launchctl unload "$PLIST_PATH" 2>/dev/null || true
launchctl load -w "$PLIST_PATH"

if launchctl list | grep -q "$LABEL"; then
    echo "Installed. Watcher active on:"
    echo "  - $HOME/.claude.json"
    echo "  - $HOME/.cursor/mcp.json"
    echo "  - $HOME/.claude/CLAUDE.md"
    echo "  - $HOME/.cursor/rules/CLAUDE.mdc"
    echo "Cursor keybindings applied at: $CURSOR_KEYBINDINGS"
    echo "Logs: $LOG_DIR/mcp-sync.log"
else
    echo "Warning: agent did not register. Check $LOG_DIR/mcp-sync.log" >&2
    exit 1
fi
