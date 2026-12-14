# ntk — need-to-know

<img src="plugins/ntk/icon.svg" alt="need-to-know icon" width="96">

Claude Code sessions share only the context they need, only with the session that needs it, only when it needs it.

ntk is a message protocol for Claude Code sessions (desktop app Code tab, terminal CLI, and remote SSH sessions), with a small runtime, a plugin, a CLI, and skills. It cuts wasted tokens through the protocol, not by trimming text:

1. **Only to the session that acts.** One recipient per message, no broadcast, no rewrite chains.
2. **Wake only when needed.** Tasks and questions wake the receiver. Notes wait for its next turn.
3. **Handle once.** Every message has a key. Delivery is checked by code, handling by the model.

## Install

Requirements: macOS (Apple silicon) or Linux (x64, arm64), Claude Code 2.1.334 or later (below it `ntk-state` doesn't load; run `claude update`), `curl` or `wget`, `gzip`, `shasum` (macOS) or `sha256sum` (Linux), and `git`.

To have an AI agent such as a Claude Code session install it for you, point it at [llms-install.md](llms-install.md).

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

Turn on auto-update for the `need-to-know` marketplace (third-party marketplaces start with it off). The binary follows the plugin version on the next session start. In a session, the `ntk-setup` skill walks through updates, remote machines and uninstalling.

Before you update, read **Action needed** in [CHANGELOG.md](CHANGELOG.md) for each newer version: some versions need every linked machine updated together. With auto-update on, this computer may already be on the new version: when `ntk status` warns about the version of a linked machine, read CHANGELOG.md and update that machine too.

## Remote machines

`ntk remote setup <ssh alias>` installs ntk on an SSH host and `ntk link add <ssh alias>` connects it. Run `ntk help` for the options.

Work on a remote goes most smoothly when a session on this computer starts the remote session (a desktop-app session started on a saved SSH connection). The app then carries messages both ways between that remote session and the session that started it (with the sessions it started), and wakes the recipient. A remote session a person opened directly exchanges messages with this computer's sessions by their `Remote Control` row names in ListAgents, directly and waking the recipient, when Remote Control is on at both ends (otherwise it reaches through the app only sessions on its own SSH connection). When ntk's hooks run in it (see the install below), ntk relays its other messages to the recipient's machine, where they are attached on the recipient's next turn (and the hub may send a task or question on through the app to wake the recipient — not yet confirmed end to end); without the hooks, the session sends them with `ntk post`.

`remote setup` uses the remote claude to install this marketplace (`whybe/ntk`) and the two plugins on the remote host too, and that plugin downloads the binary of the same version. ntk's hooks run in remote sessions only with this install: when the desktop app copies this computer's plugins to a remote session, it may leave the hooks out. A session without hooks still gets its address whenever it runs an `ntk` command, but messages to it are not added to its turns; it sees them only with `ntk inbox`. If remote sessions open one known folder, add `--dir <remote folder>` to install at `local` scope in that folder (confirmed to work; `user` scope alone on a remote is not yet confirmed). If the remote already has an older folder marketplace named `need-to-know`, move it first (the `ntk-setup` skill walks through it).

For a remote that cannot reach the internet, `--from <folder> --plugin` sends files from this computer. Build the folder from a release of this repository:

```bash
mkdir ntk-from && cd ntk-from
curl -fLO https://github.com/whybe/ntk/releases/download/v<version>/ntk-<platform>.gz
curl -fLO https://github.com/whybe/ntk/releases/download/v<version>/SHA256SUMS
gunzip ntk-<platform>.gz
git clone --depth 1 --branch v<version> https://github.com/whybe/ntk m && tar -czf ntk-marketplace.tar.gz --exclude .git -C m . && rm -rf m
```

`<platform>` is the remote's: `linux-x64`, `linux-arm64` or `darwin-arm64`.

For remotes that are recreated often (for example cloud pods), list them as `[[auto_remote]]` in `~/.ntk/config.toml` and this computer's runtime places again what is missing.

When `~/.ntk` on a remote sits on a network volume (an NFS volume, as on such pods), the runtime keeps its store on local disk and a backup on the volume (`backup/<machine>/` in the old store folder), and restores the store from it after a restart — up to about a second of messages can be lost. There is nothing to set. The backup holds message text in plain form: root and the same user on another machine that mounts the volume can read it, so keep keys and tokens out of messages there.

## Keeping wakes cheap

One wake costs about the length of the woken session's context times the number of calls in that turn. ntk sends and wakes less; the rest is up to you:

1. Hand over long-running sessions before their context gets too long.
2. Don't change settings that break the prompt cache in the middle of a session (fast mode, model, plugin MCP servers).
3. Don't delay wakes to batch them later ("wake everyone in a few minutes"): past the cache lifetime, the whole context is written again.

## Uninstall

```bash
ntk uninstall
```

## License

MIT. See [LICENSE](LICENSE).
