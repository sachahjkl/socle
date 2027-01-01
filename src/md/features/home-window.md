# Loaded Home window

The installed bundle check needs evidence from the same window a person opens. Launch and renderer visibility can
both succeed before the configuration is available. The window does not grant trust for the check. It uses the
normal folder confirmation and evaluation. The explicit `--trust-home` argument applies to the named folder.

Readiness belongs to the frame. The Overview must emit its evaluated home heading for the current trusted folder.
An AppKit callback passes that result to Trame before drawing. Trame proves presentation separately. An old Overview
does not qualify during reload, trust confirmation, an error, a pending draft evaluation or another page.

A load identifies its request. A draft evaluation identifies the draft it read. A newer load or draft invalidates
earlier results. The evaluation worker checks these revisions before starting Nix and while waiting for it.
The package index uses the same cancellable Nix process runner and belongs to the load that supplied its Nixpkgs.
Only the process tree started by the request is closed. Private capture files avoid waiting for pipe readers
during cancellation. Reserve a reply before admitting work so a full post queue cannot strand a busy state.

The picker accepts a managed folder or its flake.nix. Both choices go through the same folder validation and trust
step. A closed panel does not deliver a selection.

The startup worker must open the chore queue before preparing DevTools. If allocation fails, startup ends before
opening a window. A build without DevTools still needs the chore queue. If preparation is refused, the startup
worker drains the chores and stops startup. The window submits a prepared server once after opening. It owns the
server until shutdown, including when submission is refused.

If the host fails to open, the interface thread detaches the prepared server without a UI state. A shutdown worker
finishes the server before draining chores. The interface uses an event wait for shutdown even without a live host.

Close the post queue before draining workers so a full queue cannot hold a producer.
The shared shutdown adapter runs on the initial thread, including for an offscreen host. Use a fresh process for
headless tests that close the application. Run session cleanup before closing the application on that thread.

Keep a refused save attached to its folder. Before reloading Home or selecting another folder, let that save
finish. A load reply cannot replace a newer draft, even if its save has already finished. It cannot change folders
while the newer draft belongs to the current folder.
On every desktop, start a discard after the current draft save finishes. Keep the latest draft in memory while
Git runs. If an edit arrives after admission, record its revision and defer its save until Git reports the result.
Use a dedicated Trame worker and reserve its interface reply before admitting a discard. A full chore queue
must not delay the decision. Set one deadline on the discard worker for all Git commands, including Home identity checks.
Run Git in a Trame process tree. If Git exceeds the deadline, stop its tree and account for an exit that already
succeeded. If the restore command's end cannot be confirmed, report the failure and leave the draft file untouched.
The discard worker publishes the decision independently of the interface reply. During close, wait for that
decision before saving the draft. A successful discard cancels the save of the revision it accepted. If Git
refuses the discard or a newer edit exists, save the latest draft before waiting for unrelated work.
Keep the managed Home identity check on macOS and the generated flake and input restoration on other desktops.
Report a failed discard in the window. After a successful retry of a draft write, clear its save error and
rearm evaluation if the failure stopped it. Keep any evaluation error until evaluation replaces it.

Close admission for ordinary draft replacements before starting the first shutdown worker. It saves the draft
and app preference before draining the ordinary workers. When a discard is pending, save the preference before
waiting for Git. Serialize only draft replacement on the workers. An
earlier save already replacing its file can finish, but cannot overwrite the close save.
Serialize the complete draft before replacing its file. If serialization fails, keep the previous file and
report a failed save. The shutdown worker reports whether every necessary final save succeeded. A failed save
does not skip worker cleanup, native teardown or another necessary save. A refused worker leaves the close incomplete.
Withdraw every host after shutdown admission. Trame closes the post queues and detaches the frame callbacks
before it dismisses native panels. On macOS, detach view persistence before retiring the host to preserve
the open views without waiting for disk on the interface thread. The interface thread destroys the host before
the second worker finishes view persistence.

On the main thread, admit a single watchdog before closing panels, detaching producers or retiring the host.
Use one absolute ten-second deadline through native destruction and the last worker. Each worker inherits
that deadline. A worker refusal does not restart the clock, even if the caller retries within the scope.
If the watchdog refuses admission, leave all close state untouched. Apply the same rule to a failed open's
prepared resources. End the admitted scope when it returns, including on worker refusal. A deliberate relaunch
starts after the close scope ends and has its own budget.

On expiry after admission, the process exits with code 124 without freeing data that a worker can still use.
Home requests own their inputs and reply link. A close does not wait for a package build or for a load that has
not reached Nix.

The shutdown tests run on a fresh process's main thread. The fixtures report readiness over a FIFO and block on
a separate FIFO. They do not depend on terminal job control. If the test process exits early, closing its last
writer lets the fixtures exit. The package search test checks the process group before close and checks that both
the leader and its descendant exit before releasing that writer.

See [Development](../../../docs/development.md#installed-app-with-a-loaded-home) for the installed bundle fixture.
