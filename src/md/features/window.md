# The window

On macOS, Trame removes the LaunchServices process serial number before startup selects a command or a configuration.
A Finder launch can then take the default path. A version query returns before socle opens the configuration.

## Reading a configuration

When macOS cannot find Nix, changing folders cannot help. Give this state the full workspace.
Offer the official installation guide and a retry of the same folder. Keep file selection in the File menu.
Reserve configuration diagnostics and paths for a failure that concerns the selected configuration.

Use Midnight's solid background and the Machined finish. Raised panels separate related controls without a second
set of shape and spacing overrides. Small section titles leave room for the values and their sources.
Keep the host and running version in one place. Use a short version label when the demo marker needs the space.
On narrow windows put the selected option before the list
so its control stays reachable. Sort paths with the evaluation, once per result.
Reserve the action area for the draft. A switch edits a value; only the review can start an apply.

## The pages

A sidebar, as in classeur and inspecteur, with three groups:

- **Overview** (no group): the running version, its template, the state of the updates, the space that old versions
  take, the shortcuts to the pages that people use most.
- **System**: Apps, People, Desktop, Hardware, Sound, Network, Printing, Gaming, Sharing, Start and power. The list
  comes from `socle.ui.pages`: a template can add a page.
- **Manage**: Updates, History, Templates, All settings.

The search launcher opens All settings. On macOS, Command+K also opens that page and focuses its search field.
The View and Go menus use the same search and page selection as the window. Go takes the Home pages from
the loaded evaluation, in the sidebar's order. It sends a feature's page ID, not its title or position.
During a reload, keep the last evaluated Go entries visible but disabled. Disable Search and Go while the home is
unavailable, loading or building, or a dialog owns the window. An initial load has no evaluated Go entries.
Help remains available without a configuration. It waits during a load, a build or a dialog.
Check the current state and page ID when AppKit delivers a command. An evaluation can remove a page after
the menu was shown. Publish the native menu when the evaluation, availability or current language changes.
The main Host delivers each command between complete builds. Earlier input and evaluation replies can change
which commands are valid. Later input sees the result of an accepted command.
An unavailable page or unknown ID leaves later commands eligible. Closing the window retires its queue.

Desktop choices share one card and one catalogue. Paravent appears first. It gets the same space as the other
desktops so the page presents the choice without recommending one. A small preview sits beside the text, with their
top edges aligned. On wide layouts the text and the preview use about the same height.
The accent border marks the selected card. The credit has its own click target.
The Overview uses the same logo as the Desktop page.

The template gallery and the Overview use equal columns. The gallery uses the height of its tallest template.
Each template reserves an action line for its button or status. Overview rows use the height of their tallest card.
An incomplete row keeps the same column widths.
The installer uses one list so the person can compare templates before moving on.

The window resolves a picture name to an embedded image or a glyph. It decodes the images on a worker.
Atelier uses one picture for the group and one per program. The credit appears once in the group header.

## Title bar

socle draws its own title bar (`integrated_title`): the logo, the search, where it runs, About, and the window
buttons (`ui.window_buttons`). GNOME draws no title bar for a Wayland window, so a bar left to the system had no
close button there. No preference offers the system's bar: socle has no settings file of its own, and one bar is
enough.

On macOS, Trame leaves room for the native buttons on the left. The title bar gives search priority over
the host label and brand when space is limited. The application menu provides About, Hide and Quit.
Off-screen windows keep the synthetic controls.

## About and What's new

- The info button in the title bar opens `ui.about_modal`: socle's logo (`assets/logo_{32,64,128}.png`, given once by `ui.set_logo`; the title bar draws it too with `ui.logo`), version, toolkit
  version, MIT licence, links (Website, Online release notes, Repository, Docs), Copy version, Copy diagnostics
  (target, host, NixOS release, renderer), and **What's new** as the primary action.
- **What's new** (`Page.Whats_New`) embeds `CHANGELOG.md` and renders its releases through `trame:markdown`
  (`markdown.view`: cached across frames, selectable text, clickable links). It opens from About (and
  `--page=whats-new`) and is not listed in Manage, which holds the system's own controls. When no configuration is
  loaded yet, a Back link returns to the page before it.
- On macOS, Help opens **What's new and diagnostics**. The release notes page lets the person copy diagnostics
  from memory. AppKit's About panel provides the application information.

## The bar of changes

A bar at the bottom of every page, shown only when the draft differs from the applied version: "3 changes", "Review",
"Discard". During an apply, the same bar shows the stage and its progress, so the person can keep browsing. The bar is
the only place that says that changes wait: the pages mark each changed value with a dot and say nothing more.

## Words

The window uses the person's words. The NixOS words appear only in All settings and with the "expert words"
preference.

| NixOS | socle |
|---|---|
| generation | version ("Version 214") |
| rebuild, switch | apply |
| build (a derivation) | prepare |
| flake input | source |
| Nixpkgs | the software catalogue |
| garbage collection | free space |
| option | setting |
| module (in `custom/`) | code |

## As built

- **One model, two sources** (`src/model.fm`, `src/source.fm`). What the window shows is an evaluation of the
  folder (`socleInfo` of the library: the values that result, the templates' values, the facts of each page's options,
  the pages, the popular apps with their versions, the gallery) and the person's layer as a JSON tree. `--demo` reads
  a kept evaluation of `tests/demo` (`src/demo/info.json`, made by `socletool demo`): the demo and a real system go
  through the same pages and the same code.
- **A value shown** is the draft's when the draft sets it, else the evaluation's. A value set equal to the template's
  is not kept: the template's shows again. The evaluator evaluates the folder `EVAL_DELAY_MS` after the last change;
  its answer replaces the evaluation, or says why the draft does not evaluate (the review then refuses to apply).
- **The pages of NixOS's own options** (Hardware, Sound, Network, Printing, Gaming, Sharing, Start and power) come
  from `socle.ui.pages` (`nix/modules/pages.nix`): each option's control from its type (a switch, a segmented choice,
  a number), its title from its description. A page added by a template shows the same way.
- **The apply** (`src/apply.fm`): `nix build --log-format internal-json` on a worker, its progress posted to the
  bar (downloads, builds, what it does now); then `pkexec socle helper try` and the countdown; keep, go back, or the
  helper's timer; then the commit of the layers. In the demo, preparing is a clock and the helper is the window.
- **The versions** are the generations of `/nix/var/nix/profiles/system`, each joined to the commit whose layers'
  hash it carries (`socle-revision`).
- **No configuration in the folder**: the setup page writes `/etc/socle` from a template (`socle helper init`), with
  this machine's hardware (`nixos-generate-config`) and its people (`/etc/passwd`, administrators from `wheel`).

`socletool film` drives the demo headless on the graphics card (`tools/socle_film`, trame:film): the site's film and its
pictures come from it. `nix run .#vm` starts a virtual machine that socle manages for real (`nix/vm.nix`).

## At rest

The window does no work at rest. The evaluator, the builder and the catalogue sleep until a change, a query or an
apply. The Overview's state of the updates comes from a check at start and then once a day, on a worker.

The opt-in folder test reads a real configuration on a fixture worker. It shares the window's read procedures
because it checks the evaluation and version history without building or switching the system.
