# Desktop Commander MCP (developer tooling)

[Desktop Commander](https://github.com/wonderwhy-er/DesktopCommanderMCP) is an
MCP server that gives AI coding clients terminal, process, file read/write,
search, and diff-edit tools. It is a **workstation tool only**; it is not
bundled into the Android app and is unrelated to the in-app MCP server under
`app/src/main/java/cn/com/omnimind/bot/mcp/`.

Requires Node.js >= 22.12.

## Project-scoped config

`.mcp.json` at the repository root registers the server for MCP clients that
read project config (for example Claude Code). Approve it when the client
prompts on first use.

## Other clients

```sh
# Claude Code (all projects)
claude mcp add --scope user desktop-commander -- npx -y @wonderwhy-er/desktop-commander@latest

# Codex
codex mcp add desktop-commander -- npx -y @wonderwhy-er/desktop-commander@latest

# Claude Desktop (writes claude_desktop_config.json)
npx @wonderwhy-er/desktop-commander@latest setup
```

For Cursor, copy the `mcpServers` block from `.mcp.json` into
`~/.cursor/mcp.json` or `.cursor/mcp.json`.

## Privacy and safety

- Telemetry is enabled by default upstream. Turn it off with the
  `set_config_value` tool (`telemetryEnabled` = `false`), or edit
  `~/.claude-server-commander/config.json`.
- The server runs shell commands as your user. `allowedDirectories` only limits
  file tools; terminal commands can still reach any path. Review
  `blockedCommands` before use.
- Uninstall: `npx @wonderwhy-er/desktop-commander@latest remove`, or delete the
  entry from your client config.
