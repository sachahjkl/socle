# Changelog

All notable changes to socle are listed here. The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and the versions follow [semantic versioning](https://semver.org/).

## [0.17.3] - 2027-01-01 12:51

### Added
- **Seven-day trial.** About shows the time left. All features stay free after the trial ends.

### Changed
- **Mac installation.** Finder shows Socle beside the Applications folder. The background shows where to drag the app.

### Fixed
- **Single-line fields.** Text stays visible as you type. On Windows, the caret and selection stay aligned with the text while fonts load.

## [0.17.2] - 2027-01-01 04:24

### Added
- **Socle app updates on macOS**: Check for and install signed app updates from Socle Updates in the Help menu. Restart Socle when you are ready to use the new version.
The restart keeps your managed folder and any explicit light theme or window size.

### Changed
- **Show where Socle is developed.** The site footer now says “Developed in France” alongside the French flag.

### Fixed
- **Show failed app update checks.** The Socle Updates page shows the check error next to an update that remains available to install.
- **Keep drafts and update settings when Git stalls.** Socle stops waiting for Git early enough to save the draft and saves the update setting independently. A successful draft save lets evaluation run again.
- **Keep the last draft when closing during a discard.** Socle waits for Git on every desktop. It keeps newer edits or the draft Git could not discard. Save errors identify the affected file and stop an automatic restart.
- **Keep the close deadline active during window destruction.** If native teardown stalls, Socle exits when the same ten-second deadline expires.
- **Keep the last saved files when a save fails.** Socle stops the restart if it cannot prepare the draft or update preference for writing. If Git refuses to discard the draft, Socle saves it before waiting for other work to finish.
- **Keep Home edits when Git refuses a discard**: Closing Socle saves the pending draft if Git cannot restore the recorded draft.
A reload that started before the last edit cannot replace it. Window retirement uses the same ten-second shutdown budget.
- **Keep Socle closed when a save fails during restart**: Socle finishes closing. It restarts only after it saves any pending Home draft and app update setting.
- **Startup and Home persistence**: Fix a macOS crash before the first window. Keep pending Home edits when reloading or
opening another folder. Closing Socle saves the latest draft before stopping updates and respects an accepted discard.
Saving the automatic update setting keeps other preferences.

## [0.17.1] - 2026-12-31 12:04

### Added
- **Public download for macOS**: get the Apple Silicon disk image and its SHA-256 file from the Socle website.
- **Third-party notices**: Socle provides the licence and attribution records for the libraries, fonts and artwork in its application.
The Apple Silicon app leaves out Linux artwork and uses letter tiles in the Home app list.

### Changed
- **Local release preparation**: `socletool ship` keeps the commit and annotated tag local so you can publish the tag after CI passes.
- **Website downloads**: Choose the Mac app or either NixOS image on the home page. Both layouts show the release version and link to the checksums.

## [0.17.0] - 2026-12-31 05:48

### Added
- **Local Home templates on macOS**: export portable settings from a draft and import them into another managed home for review.
- **Open and reload homes on macOS**: choose a managed folder or its flake.nix, confirm trust, and reload the draft. Cancel a load or show its folder and generations in Finder.
- **Native macOS menus**: Search Home Manager settings with Command-K and use the Go menu to change pages. Close Socle without waiting for the initial load or package build.
- **Home Manager on Apple Silicon**: start or open a managed home on macOS 13 or later, edit its settings, and review and build a package. Apply the package from Terminal.

### Changed
- **Clearer interface text**: Socle uses shorter instructions and clearer status, error, and confirmation text across setup, the main window, and the installer.
- **Window drawing on Apple Silicon.** Metal now draws the text and controls in the Home Manager window directly.
- **Rysana Mono is the default monospace font.** If you selected another font, the application keeps your choice.

### Fixed
- **Installer and Region.** Socle stays open when the time zones appear. Keeping a version in the demo also works again.
- **Missing Nix on macOS.** Socle shows the installation guide and a Retry button instead of a configuration error.
It explains that the current Nix installer requires macOS 14 or later and that existing Nix installations work with Socle on macOS 13.
- **Home commands on macOS**: Keep the loaded Home pages in the Go menu while reloading. Stop opening the window if DevTools preparation fails.
- **macOS menu order**: Socle applies earlier input before a menu action and checks that the selected page is still available.
- **Finder startup**: Socle opens from Finder when macOS supplies a launch argument.
- **macOS navigation and Help**: Go lists the loaded Home pages. Navigation waits while a dialog is open. Help opens release notes and lets you copy diagnostics.
- **Home draft errors and restore**: Socle displays Nix evaluation errors. On macOS, Discard restores the recorded settings and input lock for new homes.

## [0.16.1] - 2026-12-18 21:16

### Fixed
- **Align the Region controls.** Language and Keyboard share one column. In narrow windows each list moves below its description.

## [0.16.0] - 2026-12-18 14:41

### Changed
- **Restore the original control panel.** Socle uses its solid midnight blue background, raised panels and compact controls again. All settings still shows which layer supplies each value.
- **Review system settings.** The navigation groups related pages. Narrow windows show the selected setting above the list. The action bar identifies pending changes.

## [0.15.2] - 2026-12-17 21:34

### Changed
- **Build Socle with Formula 0.23.0.** The system helper and icon tool now support the new compiler.

## [0.15.1] - 2026-12-16 23:17

### Changed
- **Formula diagnostics.** Builds now report all Formula diagnostics as errors in the project’s sources and tools.
- **Paravent's newest version.** New installs get its Wi-Fi panel, tiling, ten workspaces, battery charge and the i3 look. Its default theme is now called Modus.

### Fixed
- **Window size on Wayland**: the window contents keep the correct size when you switch between tiled and floating layouts.
- **Build with current Formula syntax.** Socle and its build tool use Trame 0.427.2 and a Formula compiler that fixes incorrect floating-point results on AMD64.
- **Updates download instead of compiling.** Every system that socle manages now uses cache.froment.software. Before, only systems with Paravent or an Atelier app did, and the others compiled each new version of socle.

## [0.15.0] - 2026-12-15 10:50

### Added
- **Flathub app store.** New desktop installs offer Bazaar. Turn off the store at setup or from Apps.
- **Paravent and desktop previews.** Compare Paravent, Plasma, GNOME and COSMIC in compact cards with previews and maker links. Open Session from the Desktop header.
- **Atelier apps.** Add or remove each Froment Software app from the Apps page on any desktop.

### Changed
- **New systems and homes use 26.11.** Socle now starts them with matching Nixpkgs and Home Manager releases.
- **App icons.** Recognise popular apps by their icons in Apps and the installer, even when offline.
- **Template and Overview cards.** Compare templates in one list in the installer and one grid in Templates. Overview cards align in equal columns.

### Fixed
- **socle can install and apply changes on NixOS 26.11 again.** Version 0.14.0 could not get administrator rights, so the installer and "Apply" failed. A system installed with 0.14.0 needs one command in a terminal, the last time: `cd /etc/socle && nix flake update socle && sudo nixos-rebuild switch --flake .`

## [0.14.0] - 2026-12-12 23:11

### Added
- **Compare settings before applying**: review the saved settings and the draft in one list or side by side.
- **Copy build output.** In Details, select and copy lines while a build runs or after it fails.

### Changed
- **Installer navigation**: Back keeps your choices. A late validation cannot advance a page or repeat an installation.

### Fixed
- **Nix configuration.** Systems and homes with no non-free packages now evaluate with Nixpkgs 26.11.

## [0.13.0] - 2026-12-07 06:15

### Added
- **Pure-Formula Socle NixOS Configuration Studio (`src_fm/`, `build.fm`, `tests_fm/`)**: standalone Formula desktop studio with non-blocking `gt:tasks` workspace scanning, `flake.lock` JSON parsing with `formula:temporal` UTC timestamps and follows edges, 3-tab UI (Modules with sticky tree view + syntax-highlighted editor + `gt:undo` + live Myers `gt:diff` + atomic save, sortable fuzzy-filtered Inputs table, and Overview/Generations with host cards, dry-run check preview/logs, Settings, Command Palette `Ctrl+K`, and toasts), plus strictly headless tests and `--frames=N` / `--bench` benchmark support.

### Changed
- **Formula v0.8.0 and Trame v0.383.0**: Socle now builds with Formula v0.8.0 and Trame v0.383.0.

## [0.12.6] - 2026-12-02 23:50

### Changed
- **Direct Vulkan renderer and smaller binary (gui_toolkit v0.375.0)**: Socle draws directly on Vulkan without wgpu-native, links with `-Wl,--gc-sections` for a smaller Linux binary, and reuses prebuilt `gt_native` in Nix and CI builds.

## [0.12.5] - 2026-12-01 13:32

### Changed
- **socle's logo in the title bar.** The title bar of the window and of the installer shows socle's logo in place of a generic icon. Buttons and pills have slightly rounder ends, and the text cursor glides to its new place.

### Fixed
- **Window buttons on GNOME.** socle draws its own title bar, with minimise, maximise and close: on GNOME the window had none.

## [0.12.4] - 2026-11-30 20:53

### Changed
- **A new monospace face and a lighter renderer**: the build's details and the debug panels use Paper Mono, and the window does less work on the graphics card (gui_toolkit v0.371.0).

## [0.12.3] - 2026-11-28 18:02

### Changed
- **Smaller install images**: the Minimal image is 210 MB smaller (1.49 GB): it no longer carries the graphics libraries that only a window needs. Both images are 41 MB smaller: they no longer carry a copy of nixpkgs, which the installer reads from the network.

## [0.12.2] - 2026-11-28 16:06

### Changed
- **Simpler About dialog and metadata**: the About dialog omits the redundant subtitle line, desktop and site metadata use the concise description, and debug panel tabs are tighter (gui_toolkit v0.370.2).

## [0.12.1] - 2026-11-28 12:44

### Fixed
- **Apply and Draft debug panels**: top-level actions (Fail the build, Evaluate now, Discard the draft) now sit above the collapsible sections instead of directly underneath an indented section's buttons.

## [0.12.0] - 2026-11-28 11:17

### Added
- **About and What's new**: the info button in the title bar opens an About dialog with socle's version, toolkit version, licence, links, copyable diagnostics, and a built-in What's new page showing every release of socle.

## [0.11.0] - 2026-11-28 00:23

### Added
- **Faster first frame**: the window shows its first frame drawn on the CPU while the graphics device starts, so Socle opens sooner.

### Fixed
- **Dropdown lists and debug panels**: dropdown rows are no longer cut at fractional display scales, and the debug window opens in release builds with its acts, toggles, tabs and header buttons aligned inside the window.

## [0.10.0] - 2026-11-27 17:47

### Added
- **Debug panels**: Ctrl+Alt+Shift+D opens socle's state beside the window: the folder's read, the draft and its evaluation, the apply and its build log, the search indexes, the installer. Their acts reach the hard cases from the demo: a read, an evaluation, a build or an install that fails, a long build log, an index read again.

## [0.9.2] - 2026-11-26 21:23

### Fixed
- **Searches no longer blink**: while a search of the time zones or of every package looks for the letters just typed, the last results stay on screen, and the page below them no longer jumps at each key.

## [0.9.1] - 2026-11-26 20:39

### Fixed
- **The light or dark look of the desktop**: on a desktop that states no preference (GNOME by default), the window follows its look again, and the marks of its checkboxes stay readable in every theme.

## [0.9.0] - 2026-11-24 11:22

### Added
- **A Region page**: the time zone, the language and the keyboard change after the install. A time zone is found by its city, its country or its offset (paris, new york, utc+9), and shows its time now; the installer searches its time zone the same way.

## [0.8.0] - 2026-11-21 10:13

### Added
- **Lower latency on Linux**: during an animation or a drag, each frame starts as late as it can and still reaches the next refresh, so it shows the newest input.

### Changed
- **Every menu filters what is typed**: a field at the top of a menu keeps the items that match.

## [0.7.0] - 2026-11-20 10:58

### Added
- **A build's details**: while a new version is prepared, Details unfolds nix's own lines above the bar (what is downloaded, what is built, what it prints), and after a failure they stay there to read.

### Changed
- **Screen lock after any delay**: the screen lock takes any delay, in hours and minutes, in a field typed part by part or set on wheels that open with a click; a switch turns it off.

## [0.6.0] - 2026-11-20 07:57

### Added
- **The documentation**: the site has a Docs section, with search: getting started in a virtual machine, installing a computer step by step, taking over a NixOS, a home on any Linux, everyday use, templates, the folder, every command, and what to do when something fails. The home page starts with the four ways in.

### Fixed
- **nix run github:sachahjkl/socle works**: the package no longer needs the toolkit as a git submodule, which a github: address does not fetch.
- **An install that stops can start again**: the disk is unmounted and closed after a failure, so Back to the review and a new try work.

## [0.5.0] - 2026-11-20 06:30

### Added
- **Your own templates**: Templates saves the applied system as a template, without its people or their accounts, in a git repository of its own that you can push anywhere; a link such as github:owner/repository#name starts a system from someone's template. The gallery shows every template of your sources, and says when one runs its own Nix.

### Fixed
- **Taking a machine over and installing work where git signs commits**: socle's own commits are never signed, so a signing key that root or the session does not have no longer stops them.
- **Discard undoes everything**: it also brings back the sources and the template links of the last applied version.
- **Notes and warnings read on one line**: the mark of a warning stands beside its title, not on a line of its own.

## [0.4.0] - 2026-11-19 21:37

### Added
- **A home on any Linux with Nix**: socle manages your own apps, shell and tools through Home Manager, in ~/.config/socle, with the same pages, review and history as a system, and no administrator. On a system that is not NixOS it starts there; on NixOS, `socle --home` opens it. Two templates start one: A developer's terminal, and Just my apps.

## [0.3.0] - 2026-11-19 20:43

### Added
- **The installer**: `socle install` opens a window that installs socle on a whole disk: language, keyboard, time zone, Wi-Fi, the disk (encrypted or not), the first account, the system to start from, a review that names the disk it erases, then the install with its progress. `socle install --disk=...` does the same in a terminal.
- **socle's live images**: a Desktop image that starts straight into the installer, and a Minimal image with a console for servers and installs over SSH. Both carry socle's base: Determinate Nix, nh and nix-output-monitor.

### Changed
- **Free space keeps as many versions as the weekly clean**: the history's button keeps the number of versions that Start and power sets, ten unless you change it.

### Fixed
- **Take a machine over that starts with GRUB**: socle keeps the boot loader that the machine has, on the disk it starts from, in place of its base's systemd-boot.

## [0.2.0] - 2026-11-19 15:48

### Added
- **Search everything**: Apps searches every package of the locked Nixpkgs, and All settings searches every option of the system.
- **Free space**: the history removes the versions beyond the newest ten and collects what they used; the window says how much space came back.
- **Try socle in a virtual machine**: `nix run github:sachahjkl/socle#vm` starts a NixOS that socle manages, its window open; every change you apply there is real, inside the machine.
- **Take a machine over**: on a NixOS that socle does not manage, socle offers to start from a template; it writes its folder with this machine's hardware and people, and nothing changes until you apply.
- **More pages**: People (accounts and administrators), Hardware, Sound, Network, Printing, Gaming, Sharing and Start and power, made from NixOS's own options; Templates to start from another system; Updates to move the sources forward with the same review.
- **socle's library, templates and base**: a managed folder's flake calls `socle.lib.configuration`; five templates (Family desktop, Gaming machine, Developer workstation, Home server, Minimal); every system gets Determinate Nix, nh, nix-output-monitor and bootvine, each one a setting.
- **socle drives a real system**: it reads `/etc/socle` (or `--folder`), evaluates it with Nix, and shows its real values, apps with the versions of the locked Nixpkgs, people and versions. Each change is saved at once and checked by an evaluation; Review and apply builds the system with its progress, tries it for 60 seconds through an administrator's password, and keeps it, goes back, or starts it at the next boot; the folder records each kept version in git.

## [0.1.0] - 2026-11-19 12:53

### Added
- **The window, on a demo system**: the overview, apps to add and remove, the desktop's settings, the bar of changes, the review, the try with its countdown and the keep, the history, the templates and every option. It drives no Nix yet.
- **The site and the film**: socle.froment.software presents socle with a film of its window, driven as a person uses it.
- **The design of socle**: what it does and how, in the intent (src/md), with ten mockups of its screens and its mark.

[0.17.3]: https://github.com/sachahjkl/socle/releases/tag/v0.17.3
[0.17.2]: https://github.com/sachahjkl/socle/releases/tag/v0.17.2
[0.17.1]: https://github.com/sachahjkl/socle/releases/tag/v0.17.1
[0.17.0]: https://github.com/sachahjkl/socle/releases/tag/v0.17.0
[0.16.1]: https://github.com/sachahjkl/socle/releases/tag/v0.16.1
[0.16.0]: https://github.com/sachahjkl/socle/releases/tag/v0.16.0
[0.15.2]: https://github.com/sachahjkl/socle/releases/tag/v0.15.2
[0.15.1]: https://github.com/sachahjkl/socle/releases/tag/v0.15.1
[0.15.0]: https://github.com/sachahjkl/socle/releases/tag/v0.15.0
[0.14.0]: https://github.com/sachahjkl/socle/releases/tag/v0.14.0
[0.13.0]: https://github.com/sachahjkl/socle/releases/tag/v0.13.0
[0.12.6]: https://github.com/sachahjkl/socle/releases/tag/v0.12.6
[0.12.5]: https://github.com/sachahjkl/socle/releases/tag/v0.12.5
[0.12.4]: https://github.com/sachahjkl/socle/releases/tag/v0.12.4
[0.12.3]: https://github.com/sachahjkl/socle/releases/tag/v0.12.3
[0.12.2]: https://github.com/sachahjkl/socle/releases/tag/v0.12.2
[0.12.1]: https://github.com/sachahjkl/socle/releases/tag/v0.12.1
[0.12.0]: https://github.com/sachahjkl/socle/releases/tag/v0.12.0
[0.11.0]: https://github.com/sachahjkl/socle/releases/tag/v0.11.0
[0.10.0]: https://github.com/sachahjkl/socle/releases/tag/v0.10.0
[0.9.2]: https://github.com/sachahjkl/socle/releases/tag/v0.9.2
[0.9.1]: https://github.com/sachahjkl/socle/releases/tag/v0.9.1
[0.9.0]: https://github.com/sachahjkl/socle/releases/tag/v0.9.0
[0.8.0]: https://github.com/sachahjkl/socle/releases/tag/v0.8.0
[0.7.0]: https://github.com/sachahjkl/socle/releases/tag/v0.7.0
[0.6.0]: https://github.com/sachahjkl/socle/releases/tag/v0.6.0
[0.5.0]: https://github.com/sachahjkl/socle/releases/tag/v0.5.0
[0.4.0]: https://github.com/sachahjkl/socle/releases/tag/v0.4.0
[0.3.0]: https://github.com/sachahjkl/socle/releases/tag/v0.3.0
[0.2.0]: https://github.com/sachahjkl/socle/releases/tag/v0.2.0
[0.1.0]: https://github.com/sachahjkl/socle/releases/tag/v0.1.0
