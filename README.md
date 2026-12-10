# ntk — need-to-know

Claude Code sessions share only the context they need, only with the session that needs it, only when it needs it.

ntk is a message protocol for Claude Code sessions (desktop app Code tab, terminal CLI, and remote SSH sessions), with a small runtime, a plugin, a CLI, and skills. It cuts wasted tokens through the protocol, not by trimming text:

1. **Only to the session that acts.** One recipient per message, no broadcast, no rewrite chains.
2. **Wake only when needed.** Tasks and questions wake the receiver. Notes wait for its next turn.
3. **Handle once.** Every message has a key. Delivery is checked by code, handling by the model.

## Install

Requirements: macOS (Apple silicon) or Linux (x64, arm64), Claude Code 2.1.330 or later (2.1.334 or later for `ntk-state`), `curl` or `wget`, `gzip`, `shasum` (macOS) or `sha256sum` (Linux), and `git`.

```bash
claude plugin marketplace add whybe/ntk
```

```bash
claude plugin install ntk@need-to-know --scope user
```

```bash
claude plugin install ntk-state@need-to-know --scope user
```

Start a new session. The plugin downloads the `ntk` binary for its own version from this repository's Releases, checks it against the checksums committed in the plugin, and starts the runtime. Check it in that session:

```bash
ntk --version
```

## Updates

Turn on auto-update for the `need-to-know` marketplace (third-party marketplaces start with it off). The binary follows the plugin version on the next session start.

## Remote machines

`ntk remote setup <ssh alias>` installs ntk on an SSH host and `ntk link add <ssh alias>` connects it. Run `ntk help` for the options.

## Uninstall

```bash
ntk uninstall
```

## License

MIT. See [LICENSE](LICENSE).
