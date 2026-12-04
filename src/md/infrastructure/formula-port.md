# Pure-Formula port

`src_fm/` implements Socle as a standalone pure-Formula desktop application over `gui_toolkit/src_fm` (`gt:*`) and the Formula standard library (`formula:*`). It has no Odin, C, Rust, or Zig dependencies and compiles into a static ELF64 binary on Linux or a native PE32+ binary on Windows through `build.fm`.

## Purpose

- Browse and edit a NixOS flake repository (`flake.nix`, `flake.lock`, `hosts/`, `modules/`, and Socle's `nix/` tree) without blocking the interface thread.
- Inspect every locked input in `flake.lock` with fuzzy search, direct-root filtering, and `formula:sort.pdq_sort` sorting.
- Review edits with live Myers line diffs before saving atomically or running flake checks.

## Architecture and decisions

- **Zero global state.** One heap-allocated `Socle_App` holds all UI state, worker job buffers, open file buffers, undo slab, diff arena, and parsed lock metadata. Fixed-capacity byte buffers inside model records prevent dangling slices across struct copies.
- **Dedicated `gt:tasks` worker channels.** Four independent channels separate background work so a new request never cancels an unrelated subsystem:
  - `CH_SCAN` (1): repository walk (`gt:fsx`) and `flake.lock` JSON parsing (`formula:json` + `formula:temporal`).
  - `CH_LOAD` (2): file reads into `Load_File_Job.content_buf`.
  - `CH_SAVE` (3): atomic writes (`gt:fsx.write_file_atomic`) from a UI-thread snapshot buffer.
  - `CH_CHECK` (4): non-blocking `nix` / `nixos-rebuild` dry-run checks via `os.run_process_capture_with_options`.
- **Safe teardown.** `workspace_teardown` runs `tasks.pool_cancel_and_wait` on all four channels before `host.shared_destroy` and memory release.
- **No per-frame O(N) work.** Tree parent/end indices (`ui.tree_index_build`), filtered and sorted `flake.lock` views, and Myers line diffs (`gt:diff`) recompute only when their source data changes.
- **FlakeHub classification.** Real `flake.lock` files encode FlakeHub inputs as `type: "tarball"` with a `flakehub.com` URL. The parser detects `flakehub.com` URLs, extracts `owner/repo`, and labels them `flakehub:<owner>/<repo>`.
- **Nix syntax highlighting.** `.nix` files map to `gt:syntax`'s `.Shell` tokenizer (`#` comments, strings, `${...}`, numbers, and `if/then/else/in/true/false`); `.json` and `flake.lock` map to `.Json`.

## Refused alternatives

- **Synchronous scan or save on the UI thread.** Refused because disk latency stalls immediate-mode frame rendering.
- **Arena slices inside value-copied model structs.** Refused because moving a struct with self-referential slices invalidates pointers; fixed byte buffers keep copies safe.
- **Running `nix` or `nixos-rebuild` in automated tests.** Refused because tests must stay deterministic, offline, and safe on any host machine.

## Headless verification

- `tests_fm/test_socle.fm` verifies `flake.lock` parsing, multi-threaded `gt:tasks` scanning and teardown, undo/redo + Myers diff + atomic save, fuzzy filter + `pdq_sort`, check command preview, and 1280x720 headless UI rendering across all three tabs with zero OS windows.
- `socle_fm --frames=N` and `socle_fm --bench` run headless benchmarks at 1280x720 and report layout, raster, total frame timings, and framebuffer checksum.
