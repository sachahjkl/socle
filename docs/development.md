# Development

## Setup

```sh
git clone --recurse-submodules https://github.com/sachahjkl/socle
cd socle
nix develop        # the pinned Formula compiler, prebuilt Trame native library, Rust, and git hooks
```

On Linux without the development shell, install the pinned Formula compiler, clang, lld, fontconfig and the Vulkan
loader (`libvulkan1`). socle drives `nix` and `git`: both
must be on the path at run time.

## socletool

Every step is a command of `tools/socletool`. `./build.sh` is its shortcut for `build`.

```sh
mkdir -p build
formula build --emit obj --collection trame=ext/trame/src --collection vendor=ext/trame/vendor tools/socletool -o build/socletool.o
cc -no-pie build/socletool.o -lm -ldl -lpthread -o build/socletool
rm -f build/socletool.o
./build/socletool help
```

| Command | What it does |
|---|---|
| `changelog new <type> <text>`, `check`, `preview` | a fragment of `changelog.d/`, their check, what the next version brings |
| `ship <patch\|minor\|major\|x.y.z>`, `notes <version>` | a version: the changelog's section, `src/version.fm`, a local commit and annotated tag; a version's notes |
| `logo` | `assets/logo*.png`, `assets/socle.ico` and `.project/image.png`, drawn by Trame's paint package |
| `update check-config`, `update manifest-dmg`, `update verify-dmg` | Check the Socle update identity. Sign or verify the manifest for an Apple Silicon disk image. |
| `icons` | Fetch the popular app icons from `nix/popular.nix` and refresh the embedded image and notices |
| `notices [--check]` | Generate or verify `THIRD-PARTY-NOTICES` for the application on all supported systems |
| `mockups [names]` | `docs/mockups/*.html` drawn to PNG at 1280 × 800 by a headless Chromium |
| `build [release]`, `test`, `check` | the program `build/socle` (Trame's native library first), its tests, every check |
| `installed-window <Socle.dmg> <new .png> <fixture test binary>` | the installed Home window check on the dedicated macOS runner |
| `film [out.mp4]` | the presentation film: `tools/socle_film` drives socle's window headless on the graphics card (`trame:film`), ffmpeg encodes it (NVENC when there is one): `site/socle.mp4`. `--install`: the installer on the demo; `--folder=<path>`: a check of a real folder |
| `site build <site> <out>`, `check`, `card` | the site's pages (`trame:site`) and its Docs section from `docs/*.md` and `docs/_nav.txt`, published by `.github/workflows/pages.yml`; `check` opens them in a headless Chrome (`--browser <program>`) |

`TRAME=<folder>` (or `GT=<folder>`) builds against another checkout of Trame.

`ship` runs `socletool check` before it commits. It keeps the commit and tag local.
Push the commit to master first. To check the images without publishing, run the Release
workflow manually on the selected branch or tag. The source version must have a changelog entry.
Starting with 0.17.1, push a new annotated `vX.Y.Z` tag only after CI and Apple Silicon both pass for that
commit on master. The Release workflow needs the unexpired `socle-darwin-arm64` artifact from that push.
It publishes both ISOs, `SHA256SUMS`, the DMG, its checksum, and the two update manifest files together.
It never replaces a release.

Put the Socle update public key in `assets/update-public-key.txt`. Use one line with the 32-byte Ed25519 public key
in base64url without padding. A local build accepts an empty file. Preparing or publishing a release requires the key.
Configure the corresponding private key as the repository secret `UPDATE_SIGNING_KEY`.
Keep its [encrypted recovery copy](../secrets/README.md) with the release sources.
The signing step alone receives the secret. It signs and verifies the exact disk image selected from Darwin CI.
Socle embeds the public key from the same commit that CI builds. Keep the key stable across releases.

Pages runs after a successful Release tag run, on documentation pushes to master, and on manual runs on master.
It keeps the current site while the latest stable release is older than the changelog.
The read-only `socletool site release-check <metadata.json>` command requires both ISOs, `SHA256SUMS`, the Apple
Silicon DMG and its checksum. Releases after 0.17.1 also require the signed update manifest.
The command matches the remote tag to the local changelog history. It checks the public DMG with HEAD and downloads
the checksum and manifest files without a token. The site build checks all five download URLs on both layouts.

## Third-party notices

Run `./build/socletool notices` after a change to the embedded artwork, its source records or a linked dependency.
Run `./build/socletool notices --check` to verify the checked-in file without building the application.
The standard `check` command also verifies it. Use the pinned Trame checkout and the matching Formula licence.
The command reads `LICENSE` from `FORMULA_ROOT` or from the Formula installation. If the Apple Silicon compiler
archive omits the licence, provide the matching Formula source checkout as `FORMULA_ROOT` for this command.
Cargo needs the locked Trame text dependencies for both Linux and Apple Silicon in its cache or registry.

Before packaging a public Apple Silicon build, review the artwork rights and run `notices --check`.
The Apple Silicon app embeds Socle's own artwork. Home uses letter tiles for apps and Lucide icons for templates.
Linux also embeds the desktop artwork, service marks and app icon sheets. The notice file covers both builds.
The [desktop artwork notices](../assets/pictures/desktop-notices.md) and
[popular app icon inventory](../assets/pictures/popular-apps.json) record the sources and known terms.
Resolve missing permissions or remove the affected pictures from the build before distribution.

Use the repository as the packager's application root. It copies `LICENSE` and `THIRD-PARTY-NOTICES` into
`Socle.app/Contents/Resources` before signing. Darwin CI requires both input files, checks the installed app,
and compares both files with the repository copies on the final read-only image after verifying its signature.

## Apple Silicon macOS

The public Apple Silicon DMG is in GitHub releases from 0.17.1. The
[Darwin CI workflow](https://github.com/sachahjkl/socle/actions/workflows/darwin.yml) checks the source disk image.
Trame signs the app with a local ad hoc signature and no notarization. For public installation, see
[Home on macOS](home.md#on-macos).
Use macOS 13 or later for Socle.
Install the Xcode Command Line Tools, Rust with Cargo, Git, and the pinned Formula compiler
with the `darwin` target. Use the Darwin-capable Trame checkout. Build from the repository root:

```sh
mkdir -p build
formula build tools/socletool --target darwin --emit obj \
  --collection trame=ext/trame/src --collection vendor=ext/trame/vendor -o build/socletool.o
clang -arch arm64 -mmacosx-version-min=13.0 build/socletool.o \
  -framework AppKit -framework CoreFoundation -framework CoreGraphics -framework Network \
  -framework QuartzCore -lobjc -o build/socletool
./build/socletool build
./build/socle --version
```

Trame's build links the app, its native text library, and the AppKit and Metal frameworks. The tool checks the
app's version before it reports success. The root Nix flake still packages Linux. These commands produce a local
macOS executable.

Socle needs working Nix and Git. If you need to install Nix, the current
[Nix installer](https://nixos.org/download/#nix-install-macos) requires macOS 14 or later.
Finder does not load shell profiles. Socle checks the absolute directories
in `PATH`, the user's Nix profiles and `/nix/var/nix/profiles/default/bin`. If a prerequisite is missing, install it
and select **File → Reload Configuration**.

Start a configuration in `~/.config/socle`, or pass `--folder=<path>` for a different directory. To reopen a managed
home, use **File → Open Home Configuration…** or **File → Open flake.nix…**. Open a home only if you trust its locked
inputs and custom Nix.
The folder needs Socle's generated files and a lock for the current account, host and `aarch64-darwin`.
If you add custom Nix, stage it in the configuration's Git repository before evaluation.
Use **Cancel** to stop waiting for a load. Use **Reload Configuration** to try again.

Use **Review and build** to inspect the draft. Select **Build package** to build its activation package.
In **Overview**, copy its path or select **Show package in Finder**. Overview can also show the configuration
folder in Finder. To apply a package, run its `activate` script in Terminal as the same account.
If you apply a package, use **Reload Configuration** to refresh **History**.
Record the draft in Git yourself if you want to set the comparison point. Use Home Manager in Terminal to return to
a generation or remove old ones.

In **Templates**, export package and program switches from the draft to a new local folder. Import that folder to
add its settings to another home's draft. Review the merged settings before building. Socle reads only the two JSON
files. It does not evaluate a template folder's `flake.nix` or follow external template inputs. An export omits
account settings, custom Nix, and other settings outside the portable switches.

Nix installation, NixOS configuration, the NixOS demo and the disk installer are outside the macOS scope.

For a cross-check on Linux, use `formula build --target darwin --emit obj --cache never` on both `src` and
`tools/socletool` with the collections above. Add `--define TRAME_DEVTOOLS=true` for `src`.
Repeat with `--test` for the test objects. Add `-D TRAME_DARWIN_DESKTOP_TEST=true -D TOOLKIT_BLOCKING_CHECK=true`
for the app tests. Inspect the objects with `llvm-nm` to check the workflow's positive filter counts.
Link and run those objects on an Apple Silicon Mac.

On Linux, run the `desktop_discard_` test filter with no display. It checks close while the ordinary chore queue is
full and a Git filter is blocked. It also checks that a successful retry of a draft save lets evaluation run again.
On macOS, the `socle_app_update_policy_` filter clicks the update page controls off screen.
It checks manual request admission and refusals, both automatic update choices, and an error beside an installable offer.

### Home Manager build check

The standard Apple Silicon workflow needs no Nix on the Mac. It checks Home behavior in the tests and verifies
the signed disk image, the installed app's version, a visible window, its PNG and clean shutdown.
The installed Home window check evaluates a private draft (see below). Neither check builds a Home Manager package.

Run either real fixture only on a disposable, offline Apple Silicon Mac. Use a disposable login without personal
files or profiles. Disable all network access for the login, Launch Services and their children. Do not start a Nix
daemon. The tool checks the standard daemon socket and wraps fixture Nix and its builders in a network-denying
sandbox. The opt-in value attests to runner isolation. The tool cannot verify how you isolated the machine.

Pre-provision the dedicated local store at `/nix/store`. Give the fixture login write access to the store and its
database under `/nix/var/nix/db`. Put the single line `socle-offline-home` in `/nix/.socle-offline-fixture`.
Populate the store with the locked inputs and all Darwin build dependencies. The fixtures disable substitutes
and remote builders. They fail on a missing dependency. They never use the daemon.

Keep the logical store path `/nix/store`. Nix can build in a rooted local store only on Linux.
A different logical store path cannot use the prepared Darwin closures. See
[Nix local stores](https://nix.dev/manual/nix/latest/store/types/local-store).

Use canonical absolute paths without spaces or URL delimiters for the Nix binary directory and both fixture
sources. Supply the pinned Nixpkgs and the same Socle revision as the test binary, with Socle's lock.
Build `build/test_src` with `./build/socletool test` from the disposable checkout.

```sh
env -i PATH=/usr/bin:/bin \
  SOCLE_FIXTURE_ISOLATION=disposable-offline SOCLE_FIXTURE_STORE=/nix/store \
  SOCLE_FIXTURE_NIX_BIN="$nix_bin" \
  SOCLE_FIXTURE_NIXPKGS="$nixpkgs_source" SOCLE_FIXTURE_SOCLE="$socle_source" \
  FORMULA_TEST_FILTER=home_manager_build_on_apple_silicon ./build/test_src
```

Require `PASS 1 FAIL 0 TOTAL 1`. The test creates a temporary home and a managed Git checkout.
Socle locks the inputs, evaluates the pending draft and builds the Home Manager package without linking it.
The test checks the evaluated platform and home identity, the package revision, and the pending draft.
It never invokes activation.

### Installed app with a loaded home

Use the same store and inputs on a disposable, self-hosted GitHub macOS 26 runner with an isolated GUI login.
Set the five
`SOCLE_FIXTURE_*` variables shown above. Leave `TRAME_DEVTOOLS` unset.
Supply a local signed disk image and fixture test binary. Choose a new PNG path on the runner.

```sh
SOCLE_OFFLINE_WINDOW_FIXTURE=1 ./build/socletool installed-window Socle.dmg home-check.png ./build/test_src
```

The tool copies the signed bundle to a temporary directory. It runs only
`home_manager_prepare_installed_window_fixture` and requires `PASS 1 FAIL 0 TOTAL 1`.
The fixture records the disposable login and host in a temporary Git checkout.
The tool passes fixture selectors through Launch Services. Before it opens a window, the bundle uses those
selectors to validate the same offline store and set its private home and state directories.
The bundle refuses the fixture launch if Launch Services omits a required selector.

Trame checks the expected pending revision, disabled base feature, visible frame, PNG and clean quit.
Inspect the PNG locally for the Home Manager heading and pending settings bar. Do not publish it.
This check disables package builds and import from derivation. It never activates a configuration.
The tool removes the temporary checkout and installation after the test.

Validate Finder actions and launch on macOS 13 separately.

## Driving the window

A development build (`socletool build`) serves Trame's DevTools endpoint when you set `TRAME_DEVTOOLS=<port>`.
Use `trame cdp` to click, type and take pictures, including with `--headless`. Release builds omit the endpoint.

```sh
TRAME_DEVTOOLS=9333 build/socle --demo --headless &
build/trame cdp --port 9333 wait-for socle , click --name about , idle , shot about.png
```

On a machine with no graphics card, point `VK_DRIVER_FILES` at Mesa's software driver (`lvp_icd.x86_64.json`).

The Paravent mark in `assets/pictures/paravent.png` comes from `assets/logo.svg` in the upstream Paravent
repository (MIT). Render it to 256 × 256 pixels with `rsvg-convert`. The Atelier and program marks come from the
64-pixel PNGs in their repositories, and the Froment Software mark comes from Atelier's assets. Pack the program
logos into one row of 64-pixel cells in the order of `logo` in `assets/atelier.json`.
The [desktop artwork notices](../assets/pictures/desktop-notices.md) list the preview and logo sources.
Build each 1280 × 800 preview in a headless VM with the pinned Nixpkgs:

```sh
nix build --no-link --print-out-paths \
  .#tests.desktop-pictures.plasma .#tests.desktop-pictures.gnome .#tests.desktop-pictures.cosmic
```

Each output contains `desktop.png`. Resize it for the app without cropping:

```sh
magick desktop.png -resize 400x -sampling-factor 4:4:4 -quality 86 -strip desktop.jpg
```

Use the full Modus frame from Paravent, then apply the same resize. The app decodes the pictures on a worker.

## Installer navigation

Use Tab and Shift+Tab to select a button. Press Enter to activate it.
Back keeps the draft. When the machine is online, Next and Back skip Network.
On Review, check the disk name and size before you confirm. After a failure, return to Review to try again.

`src/installer_test.fm` runs the navigation controls off screen with the demo machine.
Socle uses the `ui.Wizard` commands directly to keep the disabled Next button and the separate disk confirmation.

## The tests in virtual machines

Opt-in: each boots a NixOS and takes minutes. They need KVM. None touches the machine that runs them.

```sh
nix build .#tests.switch    # a try that goes back by itself, a keep, a revert, Free space
nix build .#tests.install   # a folder installed on an empty disk, the disk started, then a takeover of it
nix build .#tests.image     # the Desktop ISO started on UEFI: the installer's window in sway
nix build .#tests.flathub   # the Flatpak remote and key registered before any network access
nix build .#tests.paravent  # sign in through the graphical greeter and open an Atelier app
nix build .#iso-desktop .#iso-minimal   # the live images, as a release publishes them
```

`tests.paravent` writes `greeter.png` and `desktop.png` to its Nix output.

## A change

- Comments and commit messages are in English. Comments say why.
- A change of design changes its intent file in `src/md` in the same commit.
- A change a person sees has its fragment in `changelog.d/`.
