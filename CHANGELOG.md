# Changelog

What changes for you in each version of ntk, newest first. **Read Action needed before you update**: some versions need every linked machine updated together. Each version lists what to do when you update, what you will notice, what was fixed, how it works next to other versions, and what is not confirmed yet. Dates are UTC.

## Unreleased

## 0.1.0 — 2026-12-13

### Action needed

- Notes ntk was holding for a session (relayed from a remote session the app couldn't reach, sent by `ntk post`, or a hand-over that failed) now attach at that session's next turn even when `devices` is empty. Notes already piled up attach too, up to three lines (600 characters) per turn, starting the session's next turn after you update. Nothing is marked read for you; if you don't want old ones, run `ntk read --to <session> <id> …` before updating.
- After updating, reopen sessions that were already open (or run `/reload-plugins`): a session still running the 0.0.6 plugin attaches held notes only when `hold` or `context` is on.
- From this version, an unknown field in the machine config no longer turns ntk off; it gives one warning line. So write the new `home_links` field (below) only after every open session on that machine is reopened on this version: a 0.0.6 or older session turns its ntk off when it meets an unknown field.
- `keep` and `claude_keep` in the hub's `[[auto_remote]]` keep working (one warning line, below). To switch, write `home_links = { ".ntk" = "<keep>/.ntk-<machine>", ".claude" = "<claude_keep>" }`: `.ntk` now names the folder itself.

### What you'll notice

- The panel's `Read now` now sends its request (`ntk inbox`) as a new turn in this session when the prompt box is empty, so the session reads every unread note right away (`Sent — reading them in a new turn`, or `Queued — reads them after this turn` while the session is working). With text in the prompt box it still only fills it.
- New `[[auto_remote]]` field `home_links`: a table from a path inside the remote home to the remote absolute path it should point to (for example `home_links = { ".ntk" = "/workspace/ntk", ".claude" = "/workspace/.claude" }`). When a restart empties that path, this computer's runtime puts the link back. Other paths you want to keep (`.config/gh` and so on) go in the same table.
- The old fields `keep` and `claude_keep` are read as `home_links`, with one warning line on each `ntk` command.
- ntk no longer checks the permissions of the place a link points to: a folder under a volume anyone can write to, such as RunPod `/workspace` (`/workspace/.claude`), is accepted. Volume permissions are for you and the platform. Only the folder `.ntk` points to must belong to this user or root and not be writable by others (otherwise ntk would turn itself off there, so the link is not placed). `ntk remote setup --keep` no longer asks for a sticky bit on the volume folder.
- An unknown field in the machine config (`~/.ntk/config.toml`) is a warning line, not an error: the session's ntk stays on. The old version-2 fields (`project`, `markers`, `resolve`) are still errors.
- Auto remote lines in `ntk status` and the panel: 'volume link' and 'Claude link' become one 'home links', and the person items `keep-dir`, `claude-keep-dir` and the rest become `home-dir`, `home-other` and `home-fail`.
- The Claude Code version ntk was checked on is now 2.1.345: on 2.1.345 or older the panel no longer shows the dim line `Claude <version> · ntk checked <version>`; newer versions still show it.
- New `ntk sessions`: the sessions ntk knows, one line each — name, state (`working`, `needs input`, `idle`, `offline`), age, messages held for it, machine and id, in the same order as the panel's session table. This project only; `--all` for every project, `--limit` for more lines (at most 100). Read-only.
- New `ntk name --self <name>` names the session you are in without looking up its id (`-` clears, no name shows the current one). Outside a Claude session it stops with exit code 2.
- New skill `ntk-sessions`: the model reads it when you ask "who else is in ntk right now?", "what is that session doing?" or "name this session reviewer". `ntk-diagnose` now also answers "show me what ntk saved today" with the report numbers only.
- `ntk remote auto <ssh alias> --script` prints a short `sh` snippet to add to that remote container's start command (RunPod start command, Docker entrypoint, devcontainer `postStartCommand`). It places the entry's `home_links` as soon as the container starts, before the hub reaches it or an app remote session opens, never changes the start command's working folder and never blocks the start; run it as the user that logs in to that remote over ssh. ntk does not touch ssh host keys; whether to restore them from the volume is up to you.
- `/ntk` now opens on this session's messages: `Show` starts at `This session` (messages this session sent or received). A message held for you shows the badge `Unread`, and the second line says `from <sender>` or `to <recipient>`. The health line moves to the bottom when nothing is wrong; a problem (runtime off, link down, version mismatch) still shows at the top.
- New skill `ntk-inbox`: ask a session "check my unread ntk messages" (or type `/ntk:ntk-inbox`) and it pulls what ntk is holding for it, handles each by kind and sums up in a few lines.
- New command `ntk messages`: the messages this session sent or received, read ones too, newest first, without marking anything read. `--sent` or `--received` picks one direction, `--problem` shows only failed ones, ones not delivered after 30 minutes and ones not read after 24 hours, `--held` shows only the ones ntk is keeping, and `--limit` shows more (up to 50). Inside an app session it needs no `--to`. Ask a session "did my message get through?" and the `ntk-inbox` skill uses it.
- In a session of the Claude desktop app (or a remote session the app opened), `ntk inbox` and `ntk read` no longer need `--to`: without it (and without `NTK_TO`) they use this session. Elsewhere, such as a terminal session, they may still ask for `--to`.
- Both plugins now carry display fields for plugin lists: the names `need-to-know` and `need-to-know state`, a plain description of what each one does, an icon, and their author, home page and repository. Whether the desktop app's Plugins screen shows these fields (name, description, developer line, icon) is not confirmed yet.
- `--since` and `--until` in `ntk logs` and `ntk report` accept seconds and minutes as well, in the same forms as durations in the machine config: `90s`, `10m`, `36h`, `7d` (`m` is minutes). `10m` used to be refused as a bad value. A bad value now says which forms work.
- Every command answers `--help` and `-h` with its own usage and exits with 0; before, most commands said `unknown option`. A wrong argument prints that command's usage, not the whole list.
- `ntk` and `ntk --help` group the commands: messages, state and records, setup, and internal commands that the runtime, plugin or hub runs.
- Removed `ntk measure` and `ntk request-show`, which only printed `not yet available`.
- When the app refuses to deliver a message, ntk now keeps what the app said (one line, first 200 characters, never the message body). The panel's `Failed` explanation shows it as `The app said: …`, and `ntk show <id>` shows it on that message's route line as `app refused: …`. Messages that failed before this version show no reason.
- Two new send warnings, warning only (nothing is blocked; the app refuses these anyway): `self-target` when a session sends to itself (its own id or the app id paired with it), and `short-id` when the recipient looks like a cut-off session id such as `local_82328b74`. The `ntk-messages` skill's warning table lists both.
- The warning line ntk attaches after a SendMessage now names the skill to read: `(ntk-messages skill 4)` instead of `(skill 4)`, so a session that has not loaded the skill can find that section.
- The `ntk-messages` skill is shorter: the cost-of-a-wake advice (hand over long sessions, don't break the cache, don't delay wakes to batch them) is for people, so it moved to the README, and the notes about what is unverified are gone.
- The `ntk-setup` skill now says what `--keep` does today: the volume folder only has to exist; ntk makes `.ntk-<machine>` under it for this user and does not check the volume's own permissions. It calls the auto-remote links `home links`.

### Fixed

- Notes ntk was holding for a session never reached it when `devices` in the machine config was empty (the default): the turn-start hook only attached them when `hold` or `context` was on. They now attach at the next turn whatever `devices` says; `devices` only chooses how (`context`, or a reminder row otherwise). `hold`, which keeps app-delivered notes from waking an idle session, is still off by default.
- The ntk message protocol's skill description now says only when to read it: before you send, start or brief a sub-session, finish as one, or see an `ntk` line on a send result, and before you answer, act on or pass on a message from another session. It had listed the rules themselves, so the model often answered received notes and forwards from the description alone and skipped the protocol.
- A remote you add to `[[auto_remote]]` while the runtime is already running is now picked up within a minute. Before, it showed `not run yet` and nothing happened until the runtime restarted.
- When `SendMessage` comes back undelivered, ntk now asks about a hold on the recipient's side once. The app calls the desktop send tool again inside it; before, ntk asked there too and waited 0.3 s, which slowed the tool's answer, and when the app didn't wrap the message the held line could be attached to that inner call as well.
- When the model calls `SendMessage` and the desktop send tool (`mcp__ccd_session_mgmt__send_message`) in the same turn, the desktop tool's held or warning line is no longer dropped. ntk now skips only the inner call the app makes inside `SendMessage`, the one that carries the same message.
- `ntk uninstall` (user scope) no longer reports the `need-to-know` marketplace as `already gone` while Claude still lists it. Removing it with `--scope user` takes it out of the user settings, but `claude plugin marketplace list` can keep it. ntk now checks that list after removing and, if the marketplace is still there, says so with the command that removes it from every scope (`claude plugin marketplace remove need-to-know`) and exits with 1.
- `ntk link add` no longer suggests `--force` when this machine already has a link of the same name to a different ssh alias (for example a second user on the same host, whose `machine` is also the host name). It now says the names clash and to give that remote a name that doesn't clash (`machine` in its `~/.ntk/config.toml`, for example `<host>-<user>`); `--force` would have replaced the other link.
- A new machine linked under the name of a machine you had forgotten (`ntk forget` or a removed link) was missing from the other machines' member and session tables until its next one-minute tick. A forgotten machine that came back had the same gap. It now shows up as soon as it links.
- `ntk uninstall` (its `--dry-run`, the other-runtime line and the restarted warning) and `ntk migrate` named the runtime by an old TCP address, `127.0.0.1:<port>`. Since 0.0.6 the runtime listens only on a socket, so they now show the socket path (`~/.ntk/run/<port>.sock`).
- Sending to a remote session by the address the app gives it (`bridge:session_…`) no longer gets a false `unknown-name` warning, in the send hook or in `ntk post`: ntk now reads that address as an address, not a name, and never learns it as a session name. Messages to it are still not relayed to another machine when the app refuses them.

### Compatibility

- A 0.1.0 machine links with 0.0.6 machines: the link format and the store version did not change, so you can update linked machines one at a time.
- The fix that shows a returning machine in the member and session tables at once runs on that returning machine (the one that was forgotten, or that links under a forgotten name): it needs 0.1.0. Updating only the hub does not fix it.

### Known issues

- Not confirmed yet in the desktop app: that held notes attach at the next turn when `devices` is empty, and that the panel's `Read now` opens a new turn. Both are confirmed only in the plugin test kit (Claude Code 2.1.345).
- Not confirmed yet: that an app session reads the message protocol when it receives a note or a forward. It is confirmed only in plugin evals (Claude Code 2.1.330 and 2.1.345).
- If you update with an older Claude Code in the terminal (for example 2.1.330), `claude plugin update` skips `ntk-state` because it needs Claude Code 2.1.334 or later, so the two plugins end up on different versions. Update from the desktop app, or with Claude Code 2.1.334 or later.
- Not confirmed yet: that a hold recorded on another machine always reaches the sending machine before ntk records where the message went. If it comes later, ntk may not stop the model from sending the same message again (the recipient's side still drops the copy).

## 0.0.6 — 2026-12-11

### Action needed

- Update from 0.0.5. Updating straight from 0.0.4 is not supported and was not tested; the marketplace has no way to stop at 0.0.5 on the way.
- Update linked machines together, the hub (this computer) first: the transport between machines changed, so a 0.0.5 remote does not link (see Compatibility). Remotes listed in `[[auto_remote]]` are then updated by the hub on its own. For the other remotes, a session first updates the plugins on the remote (`claude plugin update ntk@need-to-know` and `ntk-state@need-to-know` in the scope they were installed; `ntk remote setup` alone keeps an already installed older plugin), then runs `ntk remote setup <ssh alias>` again with the same arguments as the first time.
- You don't need to link again. Old fields left on link entries in the machine config (`port`, `token_file`, `tunnel`) are not read and print one warning line; you can delete them and the old token files `~/.ntk/links/<name>.token` (`ntk link remove` and `ntk link add --force` also clean up an old token file).
- After updating, reopen sessions that were already open (or run `/reload-plugins`). Sessions opened with the 0.0.5 plugin keep sending messages and running hooks, but their runtime check no longer gets an answer, so they may run `ntk serve --ensure` every minute until reopened (seen with a simulated engine; not confirmed in the real app).
- If the top level (machine section) of `~/.ntk/config.toml` has a `token_file` line, remove it. It is no longer read; ntk prints one warning line.

### What you'll notice

- When Claude Code is newer than the version ntk was last checked on, the panel shows a dim line under its top line: `Claude <version> · ntk checked <version>`. ntk keeps working as before; the line only says that version hasn't been checked yet. The status line doesn't show it.
- Machines now link over the stdin and stdout of one ssh command instead of ssh port forwarding (`ssh -R`) plus a link token: the hub runtime runs `ssh <alias> .ntk/bin/ntk bridge --stdio`, and `ntk bridge` on the remote connects it to the remote runtime's socket. Authentication is your ssh key only, and there is no link port to pick, so OS users on one host can't collide on one.
- `ntk link add` no longer takes `--no-tunnel` or `--port` (it stops with "removed in 0.0.6"). The `linked:` line and the link lines of `ntk status` (`relay pod (hub) · linked …`) no longer show a link port.
- If a remote runs an older ntk without the ssh bridge (0.0.5), `ntk status` and the panel show `remote needs upgrade` under its link line; the hub keeps retrying quietly, with gaps growing up to one minute, and links as soon as the remote is updated. The machine config line of `ntk remote check` is ✗ too, and `ntk link add` stops and asks to update the remote first.
- If ssh stalls without closing (an unresponsive network or a stopped process), the hub drops it after 45 seconds and connects again.
- The local API listens only on a Unix socket; ntk no longer opens a TCP port (`127.0.0.1:<port>`). Each OS user on a host runs their own runtime, and users with the same `port` value no longer reach each other. One runtime per user is held by the lock file `~/.ntk/run/<port>.lock`.
- Socket place: `~/.ntk/run/<port>.sock`. If ntk can't bind there (for example something that is not a socket is in the way), it binds in `$XDG_RUNTIME_DIR/ntk/` or `/tmp/ntk-<uid>/` (a 0700 folder only you use). If the home path is long, it also binds in that short place. When the runtime binds a short place it writes it to `~/.ntk/run/<port>.pid`; the CLI, plugin and panel follow it only if that folder is yours.
- `ntk init` no longer picks a port: it uses 47600 (or `--port`).
- When you don't give a name (`--machine`, or `machine` in the list), `ntk remote setup` and auto remote name a new remote machine `<host>-<user>` if its host name is already used by another remote user on this hub, another entry in the allow list, or the hub itself. Machines already linked keep their names.
- `token_file` (the local API token) is gone. If it is set, ntk prints one warning line.
- New optional `[[auto_remote]]` field `claude_keep`: for a remote that keeps `~/.claude` in a volume folder (for example `/workspace/.claude`), name that folder. When a restart removes the `~/.claude` link, this computer's runtime places the link again, and the claude, install records and sign-in inside it come back as they were. If `~/.claude` is already a real folder, it is not moved; `ntk status` shows it as needing a person.
- When auto remote can't reach a remote over ssh, `ntk status` and the panel say why: the address or port may have changed (common after a restart), the host key changed, or the key was not accepted. ntk does not change ssh config; once a person fixes `~/.ssh/config` or `known_hosts`, it retries soon.

### Fixed

- When the hub delivered a task or question on behalf of a remote sender, its result (`handed`) could be missing from the record if the receiving session recorded the message before the delivering session confirmed the send. The hub now records it as `delivered` once it sees the receipt.
- When a remote session started by a Mac session sent a note to a Mac session and the recipient held it while idle, the sender saw only the app's "not delivered" and could send it again, so it was recorded and attached twice. The sender now gets the line saying the recipient held it and not to resend. The same applies the other way: a Mac session replying to an idle remote session (for example to the `reply-to` of a message the hub delivered).
- When two OS users installed ntk on one host, the second user's install wrote the first user's runtime port (47600) and said the runtime was running — the second user had no runtime. ntk no longer uses a TCP port, so both users run their own runtime with the same `port`. If you already changed your port, you can leave it.
- On a slow machine (for example a remote that keeps its store on a network volume), `ntk serve --ensure`, `ntk restart` and `ntk remote setup` could end with "could not start" when the runtime started but did not answer within 3 seconds (the runtime came up soon after). They now wait up to 5 seconds while the runtime they started is still running.

### Compatibility

- The plugins now state the Claude Code versions they need in `plugin.json` (`engines`): ntk 2.1.330 or later, ntk-state 2.1.334 or later. There is no upper limit, so a newer Claude Code doesn't turn ntk off.
- On a machine where a 0.0.5 runtime is still running, 0.0.6 `ntk serve --ensure` recognizes it and tells you to run `ntk restart`. If a 0.0.5 runtime that could not open its socket (long home path, TCP only) is running, 0.0.6 does not start and logs `ntk restart`; `ntk restart` stops that runtime and starts 0.0.6.
- Each fix works only when the machines involved are on 0.0.6: the `handed` record needs the hub on 0.0.6, and the "recipient held it" line needs both the sending and the receiving machine on 0.0.6 (0.0.5 and 0.0.6 machines don't link, so no record crosses between them).
- Add `claude_keep` only after `ntk --version` on that machine shows 0.0.6 and its open sessions were reopened. ntk 0.0.5 rejects the unknown field as a config error: its runtime does not start, and sessions still running the 0.0.5 plugin turn ntk off. The plugin can update before the binary does. Remove it before going back to 0.0.5.
- 0.0.6 hub with a 0.0.5 remote: they don't link (the remote has no `ntk bridge`). The hub shows `remote needs upgrade` and keeps retrying, with gaps growing up to one minute; remotes in `[[auto_remote]]` are updated by auto remote, the others by updating the plugins on the remote and then `ntk remote setup` (see Action needed).
- 0.0.5 hub with a 0.0.6 remote (the remote updated first): they don't link either — the 0.0.5 hub waits for the old tunnel the 0.0.6 remote no longer opens, and neither side shows why. Update the hub first. The app still carries messages; only cross-machine records and the member table are missing until then.
- Running alongside 0.0.4 is not supported.

### Known issues

- Not confirmed yet: how Claude Code applies the `engines` range of the plugins on older versions or preview builds.
- Not confirmed yet: whether the ssh bridge works over RunPod's proxy ssh (`<pod>-<n>@ssh.runpod.io`; it needs command execution and clean stdin and stdout), and whether a hub runtime started by launchd can use your ssh key for the bridge.
- Not confirmed yet: whether, in the real app, 0.0.5 plugin sessions run `ntk serve --ensure` every minute after the update (seen only with a simulated engine); the `/tmp/ntk-<uid>` place on pods (containers); whether the lock (`flock`) works when `~/.ntk` is on a network volume (pod `--keep`). If it does not, ntk takes the lock at `/tmp/ntk-<uid>/<port>.lock` instead and logs one line.
- If the receiving machine's record reaches the sender after the short re-check that follows "not delivered", the sender still sees only "not delivered". Don't resend a note that came back "not delivered".
- Not confirmed yet: how 0.0.5 and 0.0.6 machines behave together on real machines. The Compatibility notes above come from tests.
- Not confirmed yet: whether a real RunPod pod links again by itself after a restart with only `keep` and `claude_keep` set. So far this is tested with a fake ssh only.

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
