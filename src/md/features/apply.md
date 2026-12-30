# Apply

## The draft

- The draft is the layers on disk. Each change of a control writes its layer at once: there is no Save button and
  nothing to lose when the window closes. The window keeps an undo history for its session (trame:undo).
- "Discard" brings the layers back to the last commit.
- On macOS, Discard restores the recorded settings and lock in the worktree and index of the managed home.
  If the commit has no lock, Socle leaves any existing lock alone because Git cannot establish its ownership.
  Evaluation reads the lock without writing it. This keeps the reload after Discard from replacing the baseline.
- The bar of changes counts the values that differ from the applied version. It is the JSON difference of the layers
  against `HEAD`, put in words with the titles of the options.

## The pipeline

```
draft ─▶ evaluate ─▶ review ─▶ build ─▶ try ─▶ keep ─▶ record
              │          │        │        │
              ▼          ▼        ▼        ▼ (no answer in 60 s, or "Go back")
          invalid     cancel   failed    revert
```

1. **Evaluate.** `nix eval` of the system's `drvPath`. An error stays on the draft and points at its option.
2. **Review.** The changes in words, grouped by page. A change that restarts the session (a new desktop, a new graphics
   driver, a new kernel) is marked: socle proposes "At the next start" in place of "Now".
3. **Build.** `nix build --log-format internal-json`, as the person, through the Nix daemon. The progress shows what is
   downloaded and what is built, with sizes. "Cancel" stops the process; nothing changes. "Details" unfolds nix's own
   lines above the bar (below).
4. **Try.** The helper activates the new system without making it the default (`switch-to-configuration test`). The
   window asks "Keep this version?" with a countdown of 60 seconds.
5. **Keep.** The helper makes the system the default for the next start (the profile and the boot entry).
6. **Record.** socle commits the layers. The commit message is the review's summary.

"At the next start" skips steps 4 and 5: the helper sets the profile and the boot entry, and nothing is activated now.

## Compare settings

On macOS, the pipeline ends after Build. Socle shows the Home Manager package path and keeps the draft pending.
Socle does not change the active home profile or record a commit as if it had done so.
The package build does not rewrite `flake.lock`. An earlier build cannot undo a restore in a new window.

The macOS folder load and package build can outlive the window. Their requests own their inputs and
deliver through a link that closes with the window. A queued request skips work after close. A running
request can finish without retaining the window or blocking its close. The ordinary chores still own
draft writes and restoration. Close the result queue and the native window before stopping those chores.
This releases producers waiting to post and lets the ordinary chores finish after the window closes.

The words come first. They include input updates that do not change `socle/system.json`.
On request, compare the committed layer with the draft in memory. Reading the folder again can race a save.
The window shares immutable trees with the worker. An edit detaches a tree only while a reader still owns it.
The worker formats both layers with sorted keys and prepares one document for both layouts.
The comparison uses no files, external service or staging action.

Returning to the words, closing the review or replacing either layer invalidates the request.
Only the current request can publish its document. A layout change keeps the selection.

## The build's details

- The bar's one line says how far the build is. "Details" unfolds the lines behind it: what nix starts (a download, a
  build), what a build prints, and nix's messages, as a terminal would show them. A person who waits on a long build
  sees that it moves; a person whose build failed reads where.
- The lines are the same log that makes the progress: no second `nix` process, no `nix log` afterwards.
- The build worker numbers the lines in arrival order. It sends a snapshot of the last `LOG_KEPT` lines
  with progress at most ten times per second and sends any final change when the build ends.
  The worker prepares the copy text and row index so the window only swaps snapshots.
- Trame's `ui.log_view` follows the last line until the reader scrolls up or selects lines.
  Sequence numbers keep the selection stable as older lines expire. A new build resets the selection
  and rejects late snapshots from the previous build.
- After a failure the lines stay until the next build: "Details" is still in the bar, beside the changes.
- Refused: a log file (a path the person must open, and the disk at each line), and a panel always shown (the bar is
  one line on purpose: window.md).

## Why try before keep

A change of network or of display can leave the person without a working screen or connection. As a display settings
dialog does, the helper goes back by itself if nobody says "Keep". The countdown runs in the helper, not in the window,
so a crash of the session also goes back. ([../infrastructure/helper.md](../infrastructure/helper.md))

## The history

- The history lists the generations of `/nix/var/nix/profiles/system`: number, date, and the summary of the commit
  whose layers made it. The join is the hash of the layers, written by the library in `$toplevel/socle-revision`.
- A generation that socle did not make (an `nixos-rebuild` by hand) shows "made outside socle".
- "Go back to this version" runs the same try and keep with that generation's path; nothing is built.
- After a return, the running system and the draft differ. The window says so once and offers "Use its settings": the
  layers of that commit become the draft.
- "Free space" removes the generations beyond the newest `socle.base.keepVersions` (ten unless set), then collects
  the store's garbage (`socle helper collect <n>`). nh's weekly clean keeps the same count: one setting for both. The
  count is the applied system's, not the draft's. The button shows only when there are more versions than that. The
  window shows nix's summary of the space freed.

## Subtle points

- The demo dates a new generation from its own history and the elapsed frame time. Its dates stay reproducible
  during a replay. Keeping a version needs no system clock access from the interface thread.
- One apply at a time per machine: a lock file in `/etc/socle/.git/socle.lock` holds the pipeline; a second window
  shows the first one's progress.
- The commit happens after the keep, not before the build: the revision in the system is the hash of the layers, which
  exists before any commit. A failed build leaves no commit to undo.
- A build is never wasted: a failed try keeps the built path, and a second apply of the same draft starts at "try".
