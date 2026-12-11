# Changelog

What changes for you in each version of ntk, newest first. **Read Action needed before you update**: some versions need every linked machine updated together. Each version lists what to do when you update, what you will notice, what was fixed, how it works next to other versions, and what is not confirmed yet. Dates are UTC.

## Unreleased

## 0.0.5 — 2026-12-11

### Action needed

- Update every linked machine together (see Compatibility).
- After updating, reopen sessions that were already open (or run `/reload-plugins`). Until then, on a machine without `token_file`, sessions opened with the old plugin are refused by the runtime (HTTP 401): messages still go through, but ntk records, savings and the panel are missing.

### What you'll notice

- This file. Each Release's notes are now its section here, and the `ntk-setup` skill shows you **Action needed** of the newer versions before it updates.
- `ntk link add` now says which side is which: `linked: <this machine> (this machine · hub) ↔ <remote> (remote · edge) · link port <port>`. The old line put the remote's name after "this machine".
- After the plugin downloads the binary on a new install, the `next:` line says whether the runtime is running. It no longer tells you to open a session to start a runtime that has just started; if the runtime did not start, it points to `ntk status` and `ntk logs`.
- Bug reports: the New issue page of this repository now offers a bug report form. It asks for your ntk and Claude Code versions, where the problem happened, and what `ntk status` shows.
- The local API now listens on a Unix domain socket at `~/.ntk/run/<port>.sock` (folder 0700, socket 0600). Other OS users on the same host can no longer reach it; through 0.0.4 they could when there was no `token_file`. The CLI and plugin use the socket first and fall back to TCP. The first line of `ntk status` shows `socket`, and a warning line appears if the socket could not be opened.
- Without `token_file`, the TCP port answers only `/version` while the socket is up.
- The hub now wakes a session on behalf of a remote sender (0.0.4 Known issues) without a local API token: the sending machine only needs its socket up.

### Fixed

- `ntk remote setup` and `ntk remote uninstall` stopped with "claude not found" when Claude Code on the remote was installed in `~/.local/bin` (the official install location, which a non-login SSH shell does not have on its `PATH`). They now look there too.
- After you turned on a local API token (`token_file` in `~/.ntk/config.toml`) and restarted the runtime, sessions that were already open stopped working with ntk without a word: their hooks and the ntk panel were refused (HTTP 401). They now read the token again once and carry on.
- On a machine with more than 50 sessions in a day, linked machines kept the sessions that had dropped out of its shared list, so they showed a different number of its sessions than the machine itself. Each machine now shares up to 200 recent sessions and removes the ones it no longer shares from the other machines. A session beyond that limit cannot be reached from other machines.
- When a remote session sent the same note again (same message key), the receiving machine recorded nothing: the sent message stayed pending and the panel showed "no such id" for it. The receiving machine now records it as a duplicate of the first.
- A task or ask the hub delivered on behalf of a remote sender was not trusted by the receiving session, because the app tagged the sender as `uds:…`; it was recorded under a new message key, so the same message was recorded twice and lost its `reply-to` pairing. It is now recorded under its original key.

### Compatibility

- A 0.0.4 machine reports itself as closed only when it has a local API token. So the hub still does not wake sessions for tasks and asks from a 0.0.4 remote without a token (same as 0.0.4). Updating linked machines together removes this.

### Known issues

- Not yet confirmed on real machines: that plugin hooks in real app sessions reach the runtime over the socket, that other OS users cannot reach the socket on macOS (confirmed on Linux), and whether the plugin uses the socket on Claude Code older than 2.1.330 (if not, that session's records are missing because of 401).

## 0.0.4 — 2026-12-11

### Action needed

- None. Linked machines on 0.0.3 and 0.0.4 keep exchanging; `ntk status` shows a version warning until the remote machines are updated too. Remote machines do not auto-update: the `ntk-setup` skill walks through updating them.

### Fixed

- A task or question that this computer (the hub) delivered for a remote session was refused by the app ("no live session on this machine has id …"), so the session on this computer was not woken. The hub now addresses the session by the id the app accepts.
- On a machine whose one runtime serves several projects, sessions outside one of those projects were treated as sessions without ntk's hooks, so notes to them were also delivered through the hub instead of waiting for their next turn.
- The `ntk-setup` skill: moving off the old folder marketplace now covers Claude Code versions where `claude plugin marketplace add` refuses to replace it, and warns that `claude plugin marketplace remove` also removes `local` and `project` installs in other folders. For a remote that already has an older version installed, it now has the plugins there updated first, because `ntk remote setup` does not upgrade them.

### Known issues

- The hub wakes a session for a remote sender only when the sending machine has a local API token (`token_file` in `~/.ntk/config.toml`). A default install has none, so tasks and questions from a remote session wait for the receiving session's next turn instead of waking it.
- Whether a remote that is restarted (for example a cloud pod) links again by itself is not confirmed yet.

## 0.0.3 — 2026-12-10

### Action needed

- Update every linked machine to 0.0.3 together. A 0.0.3 machine and an older one stop exchanging over their link (see Compatibility). This computer follows auto-update; remote machines do not: update each one as the `ntk-setup` skill shows, or list it under `[[auto_remote]]` in `~/.ntk/config.toml` on this computer.

### What you'll notice

- A message from a remote session you opened yourself (for example over SSH in a terminal) to a session on this computer arrives even when the app cannot deliver it ("not found"): ntk carries it over the link, and the sender's model sees one line saying so. Notes, tasks and questions are added to the receiving session's next turn.
- A task or question carried that way can wake the receiving session: the hub (this computer, which the remotes link to) delivers it through the app for the sender. The delivered message ends with one `⟪ntk m:<id> via <hub> · from <name> on <machine> · reply-to <address>⟫` line; answer the `reply-to` address, not the session that delivered it (the `ntk-messages` skill covers this).
- `ntk post` sends tasks and questions to sessions on other linked machines too. It warns when no linked machine knows the session id you gave.
- `ntk remote setup <ssh alias>` installs from this repository by default: the remote's claude adds the `whybe/ntk` marketplace and the two plugins, and the plugin there downloads the binary of the same version. `--dir <remote folder>` installs at `local` scope in that folder. `--from <folder> --plugin` stays for remotes without internet access. `--tag` is gone.
- Remotes listed under `[[auto_remote]]` in `~/.ntk/config.toml` are checked by this computer's runtime, which places again only what is missing (volume link, install records, binary, runtime, link). This is for remotes that are recreated, such as cloud pods.
- New: the `ntk-setup` skill (updates, remote machines, moving off the old folder marketplace, uninstalling) and `llms-install.md`, the install steps for an AI agent.

### Fixed

- After `ntk remote setup` placed a newer binary, the remote kept running the runtime of the older version.
- `ntk remote setup` told you to run `ntk link add` for a remote that was already linked.

### Compatibility

- A 0.0.3 machine does not exchange anything with an older machine over their link (sessions, delivery records); `ntk status` and the panel show a warning. Messages still go through the app, and the exchange starts again once both sides run 0.0.3. This mixed state is not confirmed on real machines yet.
- The message store is upgraded on the first start (store version 15). Running an older ntk on it afterwards is not tested.

### Known issues

- The app refuses the hub's delivery of a task or question, so the receiving session is not woken. Fixed in 0.0.4.
- Whether a remote that is restarted (for example a cloud pod) links again by itself is not confirmed yet.
- Whether ntk's hooks run in remote sessions when the two plugins are installed on the remote only at `user` scope is not confirmed yet. Installing at `local` scope in the remote folder (`--dir`) is confirmed.

## 0.0.2 — 2026-12-10

### Action needed

- None for a new install: follow README.md.
- If you used ntk before from a folder marketplace (`~/.ntk/marketplace`), remove that marketplace before adding `whybe/ntk`: a user can have only one marketplace named `need-to-know`. Removing it also removes its plugins.

### What you'll notice

- First public release. Installing the two plugins is all it takes: on the next session start the plugin downloads the `ntk` binary of its own version from this repository's Releases, checks it against `plugins/ntk/SHA256SUMS`, writes `~/.ntk/config.toml`, and starts the runtime.
- With auto-update on for the `need-to-know` marketplace, the binary follows the plugin version on the next session start.
- Everything ntk prints, and everything it adds for the model, is in English. Message headers are `[task]`, `[ask]`, `[note]`, `[fwd]` and `[resend]`, ending with `· reply: yes` or `· reply: no`.
- A session that ntk's hooks do not run in still gets its address whenever it runs an `ntk` command (`ntk hello` does only that).
- `ntk uninstall` removes the plugins before deleting `~/.ntk`, so the plugin does not download the binary again.

### Compatibility

- macOS (Apple silicon), Linux x64 and Linux arm64.
- Claude Code 2.1.330 or later for `ntk`, 2.1.334 or later for `ntk-state`.

### Known issues

- When the desktop app copies this computer's plugins to a remote session, it may leave the hooks out. Messages to such a session are not added to its turns; it sees them only with `ntk inbox`.
