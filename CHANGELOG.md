# Changelog

What changes for you in each version of ntk, newest first. **Read Action needed before you update**: some versions need every linked machine updated together. Each version lists what to do when you update, what you will notice, what was fixed, how it works next to other versions, and what is not confirmed yet. Dates are UTC.

## Unreleased

## 0.6.6 — 2026-12-26

### Action needed

- None. You can update one machine at a time.

### Fixed

- After downloading a new version, ntk gave up if the running old version did not answer for a moment, for example on a very busy machine. The old version then kept running until the next update or a manual restart. ntk now keeps trying for up to a minute.

### Compatibility

- This already helps when you update to this version, because the newly installed version makes the switch. Messages, links and settings are unchanged.

### Known issues

- If the old version does not answer for more than a minute, it keeps running. The panel then shows `Version mismatch` with a Restart button.

## 0.6.5 — 2026-12-26

### Action needed

- None. You can update one machine at a time.

### Fixed

- When this machine passes on a task or question from a remote session, the app shows the session that delivered it as the sender. ntk picked that session without looking at its project, so a message could appear to come from an unrelated project. Now a session in the recipient's project delivers it. If none picks it up within 5 seconds, or there is none, another session still delivers it so the recipient wakes.

### Compatibility

- The fix is in the runtime on the machine that delivers (the hub). Messages, links and settings are unchanged.

### Known issues

- If every other session in the recipient's project was closed within the last day, delivery by another session can take about 5 seconds longer.

## 0.6.4 — 2026-12-26

### Action needed

- None. You can update one machine at a time.

### Fixed

- When the app refused a message and the same text was sent again to another name for that session, ntk attached the receipt to the refused message. The one that arrived kept showing `Waiting`. The receipt now goes to the message that arrived.
- The panel could say `<remote> needs you — ntk hooks don't run there` for a remote where they do run. It happened when the last remote session had only typed commands that don't call the model, such as `/ntk` or `/reload-plugins`. ntk now judges only sessions where its main hooks ran, or that worked for more than 5 seconds at a time.

### Compatibility

- Both fixes are in the runtime. The receipt fix works on the machine that sends, and the panel fix on the machine that sets up the remote. Messages, links and settings are unchanged.

### Known issues

- Not confirmed: a remote session that only ran a long command without a prompt, such as `/compact`, may still show `ntk hooks don't run there`.

## 0.6.3 — 2026-12-26

### Action needed

- None. You can update one machine at a time.

### What you'll notice

- When the receiving session is busy, the app holds your message until that session's turn ends. ntk now says so: the band shows `1 message you sent is queued · delivered when that session's turn ends`, and `1 queued message was delivered just now` once it arrives. Before, a held message looked the same as one with no receipt.
- If that turn ends and ntk still has no record of the message, the band says `Couldn't confirm 1 message you sent was received`. It may have arrived without a record, so check that session before resending. ntk does not tell the model to resend.
- The band line `… no receipt yet` now reads `… hasn't been received yet`: it is about the message arriving, not about an answer.
- The Claude Code version ntk was checked on is now 2.1.358: up to that version the panel no longer shows the dim line `Claude <version> · ntk checked <version>`; newer versions still show it.

### Fixed

- Messages to a subagent never get a receipt, so they stayed under `Needs a look` and in `ntk messages --problem`. ntk no longer counts them there.

### Compatibility

- The new lines need this version's runtime and plugin on the sending machine. Sessions still running the older plugin keep sending as before; their held messages show as `Waiting`.
- Sending the same message again while the app is still holding the first one now counts as a repeat to refuse, not only a warning. With the default `record` stage nothing is blocked, but the would-be refusals in `ntk report` go up from this version; with `stage = "block"` the second send is refused.

### Known issues

- The new lines have been tested with the app's recorded answers, not yet in a live app session.

## 0.6.2 — 2026-12-23

### Action needed

- None. You can update one machine at a time.

### What you'll notice

- The Claude Code version ntk was checked on is now 2.1.355: on 2.1.354 and 2.1.355 the panel no longer shows the dim line `Claude <version> · ntk checked <version>`; newer versions still show it.

### Fixed

- The bridge loss rate in `ntk report` could come out far too high. When this machine stored a message from another machine, the session it was for was counted as a session on another machine, so messages that arrived fine within this machine counted as lost.
- A message that a busy session received more than 30 minutes late stayed `pending`, and the recipient recorded it under a new id. When the receiving session matches, ntk now looks back up to 24 hours for the sent record.
- A message in which the app changed `@` to the full-width `＠` on its way to another machine did not pair with its sent record. ntk now treats the two as the same message.

### Compatibility

- The `＠` fix needs this version on the receiving machine. Messages still go as before.
- Pairing a message that another machine received more than 30 minutes late needs this version on the sending machine.
- Records that already failed to pair before the update stay as they are.

## 0.6.1 — 2026-12-21

### Action needed

- None. You can update one machine at a time.

### Fixed

- A `[fwd] m:<id>` message that reached its recipient stayed `pending` in `ntk messages --problem`, and the recipient recorded it under a new id. The sender recorded the fingerprint of the forward with the original filled in, while the app may deliver only the line the model wrote. A forward's fingerprint now uses only its first line, so both sides match.

### Compatibility

- A forward between a machine on this version and one on 0.6.0 or older still may not pair (the older side keeps the old fingerprint). Messages still go.
- A forward sent in the 30 minutes before you update may still stay `pending` after the update: its sent record keeps the old fingerprint.

## 0.6.0 — 2026-12-20

### Action needed

- None. You can update one machine at a time.

### What you'll notice

- When a message to a session on another machine is relayed, the `ntk:` line after the send result no longer ends with an address or name to use next time. The app's SendMessage rules tell the model not to take a session id from tool output, so keep sending to the same recipient: ntk swaps in that session's Remote Control address when it knows it, and relays the message when the app refuses.
- To answer a task or question the hub delivered on behalf of a session on another machine (its last line is `⟪ntk m:… via … · from … on … · reply-to …⟫`), the model now replies to the message's `from` as with any other message, in header form with the same subject. ntk sends that answer on to the `reply-to` session instead of the hub session that delivered the message.

### Fixed

- An answer to a message the hub delivered on someone's behalf went to the hub session that delivered it when the model followed the app's rule of replying to `from`, so the original sender never got it.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.5.x machines. Answers are sent on to the `reply-to` session only when both the plugin and the runtime on the answering machine run 0.6.0 and the message arrived after the update; otherwise such an answer goes to the hub session that delivered the message, as before. Sessions opened before the update keep their old hooks until reopened.
- The minor version goes up because the relayed `ntk:` line after a send result changes shape (it loses its ending hint); commands, `--json` fields and the message format are unchanged.

### Known issues

- Not confirmed yet: whether the app accepts the swapped recipient for such an answer. In `auto` permission mode the app is expected to refuse it, and ntk then relays the answer.

## 0.5.9 — 2026-12-20

### Action needed

- None.

### What you'll notice

- The Claude Code version ntk was checked on is now 2.1.353: on 2.1.353 the panel no longer shows the dim line `Claude <version> · ntk checked <version>`; newer versions still show it.
- When a message to a session on another machine is relayed, the `ntk:` line after the send result now ends with that session's current Remote Control address (`bridge:session_…`) to put in `to` next time, instead of a ListAgents row name that the sending machine may not show.

### Fixed

- A message to a session on another machine could be neither delivered nor relayed, with no `ntk:` line after the send result, when the plugin's relay request to the local runtime did not get an answer within one second (seen on a cloud pod). The plugin now asks once more, and the line after the send result waits for that request to finish.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.5.0 – 0.5.8 machines and you can update one machine at a time. The fixes take effect when the sending session's machine runs 0.5.9. This is a patch version even though the hint at the end of the relayed `ntk:` line changes: that hint pointed to a row that may not exist, and only the model reads it; commands, `--json` fields and the message format are unchanged.

### Known issues

- Not confirmed on real machines yet: why the plugin's requests to the local runtime sometimes do not get through on a cloud pod, whether asking once more gets through there, and whether models use the Remote Control address at the end of the line.

## 0.5.8 — 2026-12-19

### Action needed

- None.

### Fixed

- A remote session that sent to a Mac session at the `bridge:…` address it had received earlier got `not found` after that Mac switched Claude accounts, because the address changes. ntk now sends such a message to that session's current Remote Control address, or relays it there when the app refuses. The sessions no longer need to swap addresses again.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.5.0 – 0.5.7 machines and you can update one machine at a time. The fix takes effect only when both the Mac that holds the receiving session and the sending session's machine run 0.5.8.

### Known issues

- Not confirmed on real machines yet: whether the app refuses every old address after an account switch, and whether the swapped current address reaches the session right away when the receiving side is not in `auto` permission mode.

## 0.5.7 — 2026-12-19

### Action needed

- None.

### What you'll notice

- In `ntk report`, section ④ is now called `Turns not opened (estimate)` instead of `Saved turns (estimate)`. Its line `turns that could have been saved` now reads `turns that would not have opened with the devices on`. The numbers are counted as before. Some of those turns did real work, which the `hold` device would have delayed to the next turn, so the line is not a savings figure. The `--json` fields are unchanged; a script that searches the text output for the old words needs the new ones.

### Fixed

- The `up` time in `ntk status` was counted from when the running runtime first saw that project, so it could look as if the runtime had just restarted. It is now the time since the runtime started. The sessions that `ntk remote check` reports as having loaded the plugin, and the open sessions auto remote counts after it sets up a remote again, are now counted from the same time.

## 0.5.6 — 2026-12-18

### Action needed

- None.

### What you'll notice

- On a Linux local disk, `ntk status` no longer warns `store writes are slow` for healthy writes of a few ms. Only where each write waits for the disk (Linux), the warning's median (p50) limit is now 20 ms instead of 5 ms; the p99 limit stays at 100 ms.

### Fixed

- When a Mac went down suddenly (power loss or an OS crash), the store could lose its last records and then reuse numbers it had already given out, so linked machines could drop new message records as already received. Now the first start after that opens the store with a new restart marker (one line in the serve log) and syncs with linked machines once more. Records the linked machines still have come back.
- After the store was restored from the volume backup, `ntk report` and the panel no longer counted this machine's earlier records. They do now.

### Known issues

- Not confirmed on a Mac that really lost power. It was tested by putting the store file back to an earlier state.

## 0.5.5 — 2026-12-18

### Action needed

- None.

### What you'll notice

- The Claude Code version ntk was checked on is now 2.1.352: on 2.1.352 or older the panel no longer shows the dim line `Claude <version> · ntk checked <version>`; newer versions still show it.
- The `store writes are slow` warning in `ntk status` now suggests moving the store to a local disk only when ntk knows the store is on a network file system. Otherwise it says to check disk load and free space first.

### Fixed

- On a machine with many records already sent to a linked machine, every acknowledgement from that machine read all of them and slowed store writes (about 70 ms each at about 49,000 records). It now reads only the records being acknowledged.

## 0.5.4 — 2026-12-18

### Action needed

- None.

### What you'll notice

- `ntk remote check` shows one `unused old records` line for older install records in deleted folders and git worktrees. Nothing to do for them.

### Fixed

- When many sessions start at once (for example every open session reloading the plugin after an update), the runtime answered each session's panel snapshot one after another, so hooks and runtime status checks could wait past their 1 s limit (`timeout` in `ntk logs`). Snapshot requests that arrive together now share one computation; only each session's own part is computed per session. With 40 sessions starting together, the longest wait dropped from about 1.3 s to about 0.1 s in our measurement.
- Auto remote kept asking a person to update older ntk installs in folders where that could not work: folders that were deleted, and git worktrees (`claude plugin update --scope local` run in a worktree goes to the main repository's record). Those records no longer show as something to do in `ntk status`. Older installs in folders that still exist are reported as before.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.5.0 – 0.5.3 machines and you can update one machine at a time.

### Known issues

- Open sessions reload the plugin while the old runtime is still running, so hooks may still time out and pass during the update to this version. Shared snapshots help from the next update on. Whether the timeouts are gone on a real machine is not confirmed yet.
- Which install record a session opened in a git worktree loads is not confirmed. If it loads an older one, that session runs the older hooks.

## 0.5.3 — 2026-12-18

### Action needed

- None.

### Fixed

- Right after an update, the runtime could stop answering for a few seconds: the old runtime then did not stop on the first try (`ntk stop: could not stop — … probe failed`), and for about a minute the new one let hooks pass without recording or deciding (`timeout` in `ntk logs`). Every open session asks the runtime for its panel snapshot when the plugin reloads, and each snapshot counted pending relay items by reading every relay item the store had ever sent. The store now keeps an index of pending relay items only, so a snapshot no longer grows with relay history. This makes those stalls shorter; it does not remove them (see Known issues).
- The store kept every relay item it had sent to a linked machine, even after the other side confirmed it. Most of these are session-state updates (about 16,000 a day on a hub with three remotes), so the store grew by several megabytes a day, and every confirmation from the other side read the whole history of that link. Confirmed session-state items are now deleted when they are confirmed. Other confirmed items are deleted by the daily cleanup once they are older than `retention`. Items not yet confirmed are never deleted. `ntk prune` counts them under replica records.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.5.0 – 0.5.2 machines and you can update one machine at a time.
- Only a store index is added, so older runtimes open the same store as before. The new runtime builds the index once when it first opens the store (about 0.15 s on a store with 140,000 relay items).
- The first daily cleanup after the update deletes the items older versions left behind. On a store with 140,000 such items this took about 0.4 s, once.

### Known issues

- When many sessions start at once, the runtime can still take about a second to answer, so a hook may still time out and pass. On the update to this version the old runtime still lacks the index, so `ntk stop` may still fail once. Whether the timeouts after an update are gone on a real machine is not confirmed yet.
- The store file does not get smaller on its own: SQLite reuses the freed space for new data, so the file stops growing instead. The volume backup copy does get smaller.

## 0.5.2 — 2026-12-18

### Action needed

- None.

### Fixed

- The name holder notice did not show when ntk did not know the holder session's title yet (for example in its first turn) — ntk took the message as delivered to the holder even when the app refused that name. Now, when the app refuses that name, the sending session's model gets the holder line after the send result. This needs `stage = "warn"` (or `block`) in the machine config, as before. In this case there is no line on your screen, because ntk cannot tell before the send whether the app will refuse.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.5.0 and 0.5.1 machines and you can update one machine at a time. The fix takes effect only when the sending session's machine runs 0.5.2.
- Sessions that were already open keep the old plugin until you open a new session or run `/reload-plugins`. While such a session runs next to the new runtime, it may show the holder line on your screen in this case even when the app delivered to the holder.

### Known issues

- The name holder notice looks only at names given with `ntk name` on this machine. Whether the model sees the holder line in the real app is not confirmed yet.

## 0.5.1 — 2026-12-17

### Action needed

- None.

### What you'll notice

- When a session sends with app SendMessage to a name given with `ntk name` and the app would not pick the session that holds that name (the app picks by title — no session has that title, more than one does, or another session does), the ntk warning line on your screen names the session that holds that name now. With `stage = "warn"` (or `block`) in the machine config, the sending session's model also gets a line `ntk: "<name>" is an ntk name — held now by <id> · … send again to that id`. If the app delivered to another session with that title, the line names that session too. ntk does not change the recipient for you.

### Fixed

- A message a session on another machine sent to a session here by its app title (the app's Remote Control route) was not matched to its delivery — the app indents every line of a message on this route, so the receiving side cut the body wrongly. Such messages are now paired with the sent message and show as delivered in the sender's records and status.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.5.0 machines and you can update one machine at a time. The name holder notice shows only when the sending session's machine runs 0.5.1. The fix for indented messages takes effect only when the receiving machine runs 0.5.1. Sessions that were already open keep the old plugin until you open a new session or run `/reload-plugins`.

### Known issues

- The name holder notice looks only at names given with `ntk name` on this machine. If ntk does not know the holder's app id yet (for example before that session's first turn), it shows nothing. Whether the model sees that line in the real app is not confirmed yet.

## 0.5.0 — 2026-12-17

### Action needed

- None.

### What you'll notice

- Taking over a name: when you name a session with `ntk name --self <name>` (or `ntk name <id> <name>`) and another session on this machine already has that name, the new session takes it over and the old session loses it — a `took name … from …` line shows. So that `manual` name belongs to one session on this machine in the `ntk name` list, and you send to that id. App titles and names of sessions on other machines are left as they are — if the old session's title is the same name, sending by name (`ntk post --to <name>` · app SendMessage) is still ambiguous, so send by id.
- For 24 hours after a session takes over a name, if unread notes are left for the old session, `ntk inbox` in the new session ends with `previous holder … has N unread — ntk inbox --to <id>`. The messages are not moved.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.4.0 machines and you can update one machine at a time. Taking over a name only touches names on this machine, so it works the same whether linked machines are updated or not. An older `ntk` command ignores the new `took` and `handovers` fields.

### Known issues

- Names are taken over only within one machine: a session on another machine with the same name keeps it, so to reach a session elsewhere, send by its id.

## 0.4.0 — 2026-12-17

### Action needed

- None.

### What you'll notice

- When a remote session a person opened directly sends to a session on this computer by its `local_…` id or CLI session id, ntk swaps in that session's current Remote Control address when it knows it, so the app delivers directly and wakes the recipient (before, the app couldn't find the recipient and ntk relayed the message). There is nothing to turn on. Messages sent by name (a ListAgents row title) are left for the app to resolve. The runtime on this computer reads each session's current Remote Control address from the desktop app's session files (two fields only, read-only) and shares it with linked machines — when you turn Remote Control off for a session, its address is dropped too. If the app can't deliver to that address, ntk relays as before. ntk's records keep the recipient the model wrote.

### Fixed

- On older Claude Code versions without streaming requests (such as 2.1.330), the panel and message relay started receiving runtime changes, and an old runtime was upgraded, one beat (about 5 seconds) late — they now switch to waiting for changes right away.
- When the first-run download of the executable ended with success but left no file (seen with some `curl` versions), it was reported as a checksum mismatch (`gz-mismatch`) — it is now reported as a failed download (`download-failed`) in `~/.ntk/run/fetch.log` and the error line.

### Compatibility

- The link format, local API version and store version are unchanged, so this works next to 0.3.0 machines and you can update one machine at a time. 0.3.0 machines pass the new address field on untouched. The address swap happens only when both the sending remote and this computer (the Mac with the recipient session) are on the new version.

### Known issues

- When the sending remote session runs in `auto` permission mode, the app refuses the swapped recipient — ntk relays the message as before, so it still arrives and this computer may wake the recipient (otherwise it is attached on its next turn), but not directly: in one measurement about 90 seconds later. In Manual and Accept edits modes, a message sent by `local_…` id was confirmed in the desktop app to arrive directly. Sending by CLI session id, and the Plan and Bypass permissions modes, are not confirmed yet. The app's session files are not a public surface and may change when the app updates — ntk then can't read the address and relays as before. For a minute after you switch accounts, a message may go to the old address and be relayed.

## 0.3.0 — 2026-12-14

### Action needed

- None.

### What you'll notice

- A failed message you sent can now be dismissed when it no longer matters (you handled it another way): the panel's `Failed` card has a `Dismiss` button next to `Retry`, and a session can run `ntk dismiss <id>` (the `ntk-inbox` skill does this when you ask). A dismissed message drops out of the status line's `Failed`, the band's "didn't go through" line and the panel's `Needs a look`; it stays in the list as a dim `Dismissed` card, `ntk messages` shows it as `failed · dismissed`, and `ntk show` adds a `dismissed` line. Only failed messages this session sent can be dismissed. The dismissal is kept on this machine only. The `Dismiss` button is not confirmed in the desktop app yet.
- A remote session a person opened directly and the sessions on this computer now reach each other through the app — directly, waking the recipient — by their `Remote Control` row names in ListAgents, when Remote Control is on at both ends (confirmed). The `ntk-messages` skill and the README now say to send by that row name — if you send to a remote session by its `local_…` id, its reply can't come back through the app. When the app can't find a recipient and ntk relays the message, the line the model gets now ends, when the recipient's title is known, with a pointer to send to that row name in ListAgents next time.
- `ntk status` now shows how fast the store writes, measured on the runtime's own writes since it started: a line under the store line such as `store writes p50 0.01ms · p99 0.40ms (200) · backup journal p50 8.2ms · p99 31ms (120) · backup copy p50 1.2s (3)`. Nothing extra is written to measure it. When the store is on a network file system it adds a warning (SQLite's WAL is not safe there) with what to write instead (`store = "<local-disk folder>"`, or remove the `store` line, and `backup = "<volume folder>"` to keep a copy on the volume). When store writes are slow (p50 5 ms or more, or p99 100 ms or more, over at least 20 writes) or volume backup journal writes are slow (p50 250 ms or more, or p99 1 s or more), it adds a warning with the same kind of suggestion, and the panel shows a short `▲ Slow store writes` · `▲ Slow volume backup` · `▲ Store on a network file system` line. These numbers only inform you; where the store goes is still decided as before.
- A new machine config field `backup = "<folder>"` picks where the volume backup goes: this machine's copy and journal go to `<folder>/<machine>/`, wherever the store is — also for a `store` you set yourself or a store on local disk by default — and if the store is missing when the runtime starts, it is restored from there. Without it, nothing changes: the backup is made only when ntk keeps the store on local disk, in `backup/<machine>/` of the store folder. This machine's folder inside it is made private to you like the store folder; the folder you named keeps its permissions, and is not used if it is a link, belongs to another user (other than root), or others can write to it without the sticky bit. If this machine's folder belongs to another user, it is not used either and the `ntk serve` log says so. `ntk uninstall --purge-store` does not delete a `backup` folder you set.

### Fixed

- On a machine whose `~/.ntk` is on a network volume mounted through FUSE (for example a RunPod pod whose volume is MooseFS, `mfs#…`, or an sshfs mount), the store stayed on the volume and no volume backup was made, because only NFS-like volumes counted as network. The runtime now also reads `/proc/mounts` when the volume is FUSE, and treats it as network when the mount is a known remote kind (sshfs, MooseFS, s3fs, rclone, JuiceFS and others) or its source names a remote host. FUSE on a local disk (such as ntfs-3g on `/dev/…`) stays as before. The store line of `ntk status` then shows `on local disk`.
- A failed message stays counted in `Failed N` and the band after `Retry` when the resend went out later than 30 minutes or under a new first line. A later message from the same session that names the failed one as `m:<id>` on its first line, to the same session (as after `Retry`), now counts as its resend once delivered.

### Compatibility

- The store version goes from 15 to 16 (one new table for dismissals). The link format and the local API version did not change, so this machine links with 0.2.0 machines and you can update them one at a time; dismissals are not sent to them.
- Going back to 0.2.0 after this: the old runtime ignores the new table, so dismissed messages count in `Failed` again until you update again.
- Going back to 0.1.0–0.2.0 after setting `backup`: the old runtime warns that `backup` is an unknown field and ignores it, so backups stop going to that folder (on a machine whose store ntk keeps on local disk, they go back to `backup/<machine>/` in the store folder, and a restore looks there). Versions 0.0.6 and older do not start with an unknown field, so remove the `backup` line before going back that far.

### Known issues

- Not confirmed on a real MooseFS pod yet: that the store moves to local disk and the volume backup is made there.
- Not confirmed on a real pod yet: the slow-write thresholds (set from one local-disk measurement on a Mac and an earlier network-volume measurement), and that a pod with `backup` set to a volume folder restores from it after a restart.

## 0.2.0 — 2026-12-14

### Action needed

- If a remote machine's config has a `store = "…"` line pointing at a volume (pods set up from the old design example), remove it — only the default place moves the store to local disk. If that folder is not the same folder as `~/.ntk/store`, stop the runtime and move its `ntk.sqlite*` files into `~/.ntk/store` in one command (`ntk stop && mv <that folder>/ntk.sqlite* ~/.ntk/store/`): a linked hub or an open session starts the runtime again within seconds, and if it starts before the files are there it opens a new empty store and sets the moved files aside as `ntk.sqlite.moved`. If that happened, stop the runtime and put `ntk.sqlite.moved` back as `ntk.sqlite`, removing the new local store (its path is in the `ntk serve` log). A store you set stays where it is, with just a warning in the `ntk serve` log.

### What you'll notice

- When `~/.ntk` is on a network file system (an NFS volume — e.g. a pod whose home folder links it to a volume), the runtime keeps the store's SQLite files on local disk (`~/.local/state/ntk/store-…`, or `/var/tmp/ntk-<uid>/store-…`). On its first start after the update it moves the store off the volume once and sets the old files aside as `ntk.sqlite.moved`. The store line of `ntk status` adds `on local disk`.
- With the store on local disk, the runtime also keeps a backup on the volume, in `backup/<machine>/` inside the old store folder: a copy taken at most once every ten minutes when messages changed, plus a journal of new messages, presence and not-yet-sent relay lines written every second. The copy is taken on a separate thread and all volume writes run in the background, so hooks don't wait on the copy or the network volume. When the container disk comes back empty (a pod restart), the runtime restores this machine's store from that backup before it opens — messages, presence and unsent relay lines lose at most about a second, other records (such as session names and operation logs) up to the last copy — and opens it with a new restart marker so linked machines resend what it is missing. The `ntk serve` log, the panel (`↺ Restored from the volume backup — as of …`) and `ntk status` say when. A stop (`ntk stop`, `restart`, `SIGTERM`, `SIGINT`, `SIGHUP`) also writes out the journal within 1.5 s. If volume writes fail, the runtime keeps going; the panel shows `▲ Volume backup failing — …` until they work again. If a restore fails, the runtime opens an empty store and keeps the backup as `backup/<machine>.failed-<time>` so nothing overwrites it; the `ntk serve` log says how to put it back by hand.
- One slow answer from the runtime no longer turns the panel and status line into an error screen — they keep the last update and show `▲ Slow — last update …` and `Slow`. Three slow answers in a row, or a stopped runtime, still show as before; the message list does the same. If the first `/ntk` after opening a session is slow, the panel shows `○ Checking the runtime…` and asks again instead of an error. The panel's once-a-minute refresh now waits up to 5 s for the runtime (hooks, `/ntk` and panel buttons still 1 s).
- The auto-remote line in `ntk status` and `ntk remote check` now list older ntk installs left in other folders on that remote (`local` · `project` scope), with folder and version. Auto remote updates only its entry's scope and doesn't edit other folders' settings; a person decides whether to update them (`claude plugin update ntk@need-to-know --scope <scope>` in that folder · `ntk-state` too).
- Both plugins' icon is now a 256×256 PNG (`icon.png`, same picture) instead of SVG, to see whether the desktop app's Plugins screen shows a PNG icon. Not confirmed yet.
- The panel and status line no longer ask the runtime every minute; they update as soon as something changes, such as a new message or a failure (things decided by time passing — a link going quiet, how old a message is — show up within 10 minutes at most, instead of 1). The runtime streams a short line only when something changes, and the plugin asks for details only when that line changes what this session shows. A session whose panel isn't open doesn't ask when other sessions start or stop working. If the running runtime is older than the plugin, the plugin restarts it on the plugin's version (other sessions reconnect on their own). If that keeps failing, the status line shows `Runtime update failed`, the band above the prompt shows `ntk couldn't update the runtime`, and the plugin keeps retrying. If the executable on disk is still the old version, the plugin doesn't restart the runtime and shows this right away (restarting would only bring the old version back). If another plugin hooks `http.fetch` and the stream gets held back, it switches to long-polling after 20 seconds.
- `ntk status` run from a Claude Code session older than 2.1.334 now adds one line saying which ntk plugin doesn't load in that session; run `claude update` (in the desktop app, update the app instead), then open a new session. The install steps now ask for Claude Code 2.1.334 or later up front.
- The band right above the prompt now shows ntk lines only when this session has something to act on: a message you sent that didn't go through (`Open ntk` opens the panel), unread notes (`Read now`), and tasks or asks you sent with no receipt yet. With nothing to act on, ntk draws nothing there. Not confirmed in the real app yet.

### Fixed

- The status line's `Failed` and the band's "didn't go through" line stayed for a whole day even after you fixed and resent the message and it arrived. A failed message now drops out of the count once the same (or a near-identical) message you resend gets through. The status line's `Waiting` and the band's "no receipt yet" line now count only tasks and asks sent in the last 30 minutes, so messages to a recipient that can't report receipt (a session without ntk, a machine on an older version) no longer linger all day. Older ones still show in the panel under `Needs a look`, and while a link is down they stay in the count next to `Relay down`.
- The warning for the old `keep` field in `[[auto_remote]]` now prints the exact `home_links = { … }` line to write (`.ntk` is `<keep>/.ntk-<machine>` · with a `<machine>` placeholder and a note when the entry has no `machine`). Before, it showed only `".ntk" = "<folder>"`, and copying that made auto remote stop with "points elsewhere".
- After auto remote places or updates the remote plugins, the "open a new remote session" notice no longer shows when that remote has no sessions seen in the last day (since the restart, if it was restarted), and gives the count when it does. In the panel it's a dim line, not `needs you`.
- On a new machine, the first session no longer says `runtime down — could not start it (… executable not found … upgrade --from …)` while the plugin is still downloading the ntk executable in the background. It now says `ntk: downloading its executable (first run) — the runtime starts on its own when done`, and the status line shows `Setting up` instead of `Runtime off`. If the download fails, you still get the reason and the manual steps.
- On the hub, when `ntk link remove <machine>` could not restart the remote runtime (the remote entry was already gone), it wrongly said it could not remove the remote side and told you to run `ntk link remove` there. It now says it removed the remote side but could not restart the remote runtime, and to run `ntk restart` there. It also removes and restarts this machine's side first and only then restarts the remote, so a remote runtime that did come back up is less likely to be reported as a failed restart.
- On slow machines (a remote network volume, for example) where the runtime takes more than 5 seconds to start, `ntk restart` (and the restarts run by `ntk link`, `ntk remote` and auto remote) reported that it could not start the runtime, which then came up anyway. It now waits up to 30 seconds while the runtime it started is still alive. Plugin hooks and the panel's `Restart` still wait 5 seconds.

### Compatibility

- A 0.2.0 machine links with 0.1.0 machines: the link format, the store version and the local API version did not change, so you can update linked machines one at a time.
- Going back to an older version after this one: the old runtime looks in the old place on the volume and starts an empty store there (the moved records stay on local disk and in `ntk.sqlite.moved`). Updating again uses the local store and sets aside what the old version wrote meanwhile. The old version ignores the `backup/` folder on the volume.

### Known issues

- Not confirmed in the real app yet: that the panel and status line keep updating as things change — in a remote session opened from the app, and after the plugins reload. So far this was seen only in sessions without the app and in the plugin test kit.
- Not confirmed on a real pod yet: that the volume reads as a network file system, that the store moves, and that the runtime gets as fast as on local disk; that the volume backup restores the store after a pod restart; and whether a pod stop sends the runtime a signal at all (a container stop usually signals only its first process — without one, the journal holds messages up to about a second before the stop).
- The volume backup holds message text in plain form, including the full text of tasks and questions not yet confirmed by the other side, until the next copy replaces it. The folder is `0700` and its files `0600`, but the same user on another pod that mounts the same volume, and root, can read it. Don't put keys or tokens in message text on such machines.
- In the Claude desktop app's Plugins screen, need-to-know still shows the default icon, and its detail page says `Unknown developer`. The name, description and the list line `By whybe` show as expected. The plugin manifest already sets the icon and author as Claude's plugin docs describe; the docs say only Anthropic's plugin directory reads `icon`, and do not say where the detail page's developer line comes from.
- The Claude desktop app for macOS runs its Code tab sessions with `DISABLE_AUTOUPDATER=1` (seen with its Claude Code 2.1.345; the Windows app is not confirmed), so turning on the marketplace's auto-update may not raise the ntk version on a machine where you only use the desktop app (not confirmed). Update by hand there: ask a session to update ntk (the `ntk-setup` skill), or run `claude plugin marketplace update need-to-know` and `claude plugin update` for both ntk plugins.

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
