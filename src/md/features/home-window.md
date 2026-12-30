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

On Linux and Windows, close the post queue before detaching DevTools so a full queue cannot hold a producer.

Full headless tests use a fresh interface thread for startup, frames and shutdown. An earlier test can leave the
runner thread marked and the chore queue running. Drain that queue before testing startup. On macOS, use a fresh
test process because AppKit shutdown must run on its main thread. Run the session cleanup before closing its
application on that same thread.

On macOS, detach DevTools from the live interface state after the last build. Stop delivering replies and detach
picker and view persistence on the interface thread. The first shutdown worker finishes the server, joins active
Nix evaluations, package searches and ordinary chores, then discards closed replies.
The interface thread then destroys the native host. A second worker saves the latest pending draft and finishes
detached persistence. AppKit can run native completions during both joins. Each admitted worker has a deadline.
On expiry the process exits without freeing data that the worker can still use.
Home requests own their inputs and reply link. A close does not wait for a package build or for a load that has
not reached Nix.

The shutdown tests run on a fresh process's main thread. The fixtures report readiness over a FIFO and block on
a separate FIFO. They do not depend on terminal job control. If the test process exits early, closing its last
writer lets the fixtures exit. The package search test checks the process group before close and checks that both
the leader and its descendant exit before releasing that writer.

See [Development](../../../docs/development.md#installed-app-with-a-loaded-home) for the installed bundle fixture.
