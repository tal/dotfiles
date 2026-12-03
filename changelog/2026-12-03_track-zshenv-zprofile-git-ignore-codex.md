# Track .zshenv, .zprofile, git/ignore, and the Codex config

| Target | Source | Notes |
|---|---|---|
| `~/.zshenv` | `dot_zshenv` | The `. "$HOME/.cargo/env"` line is now guarded by `[[ -f … ]]` (in the live file too), so a new laptop without rustup doesn't print an error in every shell. |
| `~/.zprofile` | `dot_zprofile` | brew shellenv + `~/.local/bin` on PATH. |
| `~/.config/git/ignore` | `dot_config/git/ignore` | ⚠️ Git never reads this file: `core.excludesfile = ~/.gitignore` takes priority over the XDG ignore path. Its only line is already in `dot_gitignore`. Tracked because the user asked to. |
| `~/.codex/config.toml` | `dot_codex/encrypted_private_config.toml.age` | **age-encrypted** because the repo is public: the file lists ~50 private project paths in `projects.*`, plus MCP env and hook trust hashes. No credentials found. Codex rewrites this file all the time (trust list, `hooks.state` hashes, app version inside `mcp_servers.node_repl.env`), so expect drift — `chezmoi re-add ~/.codex/config.toml` to refresh. It references `~/.codex/hooks.json`, which isn't tracked. |

Secrets check: grepped the plaintext files for credential patterns and found nothing.
