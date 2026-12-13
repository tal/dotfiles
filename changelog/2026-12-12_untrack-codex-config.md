# Stop tracking Codex config

- Removed `dot_codex/encrypted_private_config.toml.age` and added `.codex/config.toml` to `.chezmoiignore`. The live file is untouched.
- **Why:** Codex rewrites it constantly (app versions, hook trust hashes, trusted projects), same as `.claude/settings.json`. The Dec 3 copy was already stale, and applying it would have downgraded the model and dropped the Cra MCP server.
- Supersedes the Codex part of `2026-12-03_track-zshenv-zprofile-git-ignore-codex.md`.
