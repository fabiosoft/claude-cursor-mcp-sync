# claude-cursor-mcp-sync

Keep your MCP servers in sync between **Claude Code** (`~/.claude.json`) and **Cursor** (`~/.cursor/mcp.json`) on macOS. Bidirectional, automatic, idempotent.

Add or edit an MCP server on either side — the change appears on the other within ~5 seconds.

## How it works

- A small Python script reads the `mcpServers` section from both files.
- If they already match, it exits (this is what prevents write loops).
- Otherwise, whichever file has the newer `mtime` wins and is copied to the other.
- A `launchd` agent watches both files and runs the script on every change, throttled to once every 5 seconds.

Only the `mcpServers` key is touched in `~/.claude.json`; all other Claude state is preserved.

## Requirements

- macOS (uses `launchd`)
- `python3` available at `/usr/bin/python3` (preinstalled on modern macOS)

## Install

```bash
git clone <this-repo> claude-cursor-mcp-sync
cd claude-cursor-mcp-sync
./install.sh
```

The installer:
1. Copies `mcp-sync` to `~/.local/bin/mcp-sync` and makes it executable.
2. Renders `com.user.mcp-sync.plist` into `~/Library/LaunchAgents/` with your `$HOME` substituted.
3. Loads the launchd agent (and runs it once on load, performing the initial sync).

## Uninstall

```bash
./uninstall.sh
```

Removes the agent and the script. Leaves both config files untouched.

## Useful commands

```bash
# Force a sync right now
~/.local/bin/mcp-sync

# Watch the log
tail -f ~/Library/Logs/mcp-sync.log

# Check the agent is loaded
launchctl list | grep mcp-sync

# Stop temporarily
launchctl unload ~/Library/LaunchAgents/com.user.mcp-sync.plist

# Start again
launchctl load -w ~/Library/LaunchAgents/com.user.mcp-sync.plist
```

## Caveats

- **Last-write-wins.** If you edit both files within the same ~5s throttle window, the most recently saved one overwrites the other. There is no merge.
- **Global scope only.** Per-project MCP servers (Claude's `.mcp.json` in a repo, or Cursor's project-local `.cursor/mcp.json`) are not synced — only the global user-level configs.
- **HTTP MCP servers.** Both clients support `type: "http"`, but some servers behave differently between Claude and Cursor (auth headers, transport quirks). Verify per server.
- **Direction is opinionated by `mtime`.** Claude Code rewrites `~/.claude.json` frequently for unrelated state, which bumps its mtime constantly. That is fine because the sync exits early when `mcpServers` already match; only actual `mcpServers` divergence triggers a write.

## Files

```
.
├── README.md
├── install.sh                          # idempotent installer
├── uninstall.sh                        # removes script + agent
├── mcp-sync                            # the Python sync script
└── com.user.mcp-sync.plist.template    # launchd plist with __HOME__ placeholder
```

## License

MIT
