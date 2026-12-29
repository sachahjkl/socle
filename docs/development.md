# Development

## Setup

```sh
git clone --recurse-submodules https://github.com/sachahjkl/socle
cd socle
nix develop        # the pinned Formula compiler, prebuilt Trame native library, Rust, and git hooks
```

Without Nix: Formula (`v0.6.2`), clang and lld, fontconfig, and Vulkan loader (`libvulkan1`). socle drives `nix` and `git`: both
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
| `ship <patch\|minor\|major\|x.y.z>`, `notes <version>` | a version: the changelog's section, `src/version.fm`, the commit, the tag, the push; a version's notes |
| `logo` | `assets/logo*.png`, `assets/socle.ico` and `.project/image.png`, drawn by Trame's paint package |
| `icons` | Fetch the popular app icons from `nix/popular.nix` and refresh the embedded image and notices |
| `mockups [names]` | `docs/mockups/*.html` drawn to PNG at 1280 × 800 by a headless Chromium |
| `build [release]`, `test`, `check` | the program `build/socle` (Trame's native library first), its tests, every check |
| `film [out.mp4]` | the presentation film: `tools/socle_film` drives socle's window headless on the graphics card (`trame:film`), ffmpeg encodes it (NVENC when there is one): `site/socle.mp4`. `--install`: the installer on the demo; `--folder=<path>`: a check of a real folder |
| `site build <site> <out>`, `check`, `card` | the site's pages (`trame:site`) and its Docs section from `docs/*.md` and `docs/_nav.txt`, published by `.github/workflows/pages.yml`; `check` opens them in a headless Chrome (`--browser <program>`) |

`TRAME=<folder>` (or `GT=<folder>`) builds against another checkout of Trame.

## Apple Silicon macOS

Use macOS 13 or later. Install the Xcode Command Line Tools, Rust with Cargo, Git, and the pinned Formula compiler
with the `darwin` target. Use the Darwin-capable Trame checkout. Build from the repository root:

```sh
mkdir -p build
formula build tools/socletool --target darwin --emit obj \
  --collection trame=ext/trame/src --collection vendor=ext/trame/vendor -o build/socletool.o
clang -arch arm64 -mmacosx-version-min=13.0 build/socletool.o -o build/socletool
./build/socletool build
./build/socle --version
```

Trame's build links the app, its native text library, and the AppKit and Metal frameworks. The tool checks the
app's version before it reports success. The root Nix flake still packages Linux. These commands produce a local
macOS executable.

Install Nix before opening Socle. A launch from Finder does not need the shell's Nix profile. Socle checks the
absolute directories in `PATH`, the user's Nix profiles and `/nix/var/nix/profiles/default/bin`.
Start a new Home Manager configuration in `~/.config/socle`, or pass `--folder=<path>` for another directory.
The directory must be new or hold a Socle home for this account, host and `aarch64-darwin`.
If you add custom Nix, stage it in the configuration's Git repository before evaluation.

Review the draft, then select **Build package**. Copy the last package path from **Overview**.
To apply it yourself, run that package's `activate` from Terminal as the same account. After applying, reopen
Socle to refresh the Home Manager profile in **History**. Record the draft in Git yourself if you want to set
the comparison point. Use Home Manager in Terminal to return to a generation or remove old generations.

The macOS window can use templates already in the flake. Link import and template export are unavailable there.
Nix installation, NixOS configuration, the NixOS demo and the disk installer are outside the macOS scope.

For a cross-check on Linux, use `formula build --target darwin --emit obj --cache never` on both `src` and
`tools/socletool` with the collections above. Add `--define TRAME_DEVTOOLS=true` for `src`.
Repeat with `--test` for the test objects. Linking and running those objects needs an Apple Silicon Mac.

### Home Manager build check

The standard Apple Silicon workflow needs no Nix on the Mac. It checks the generated Home Manager build command
and launches Socle from the disk image. It does not build a Home Manager package.

Run the package check on a network-isolated Apple Silicon runner that already has Nix and a prepared fixture store.
Use local flake directories for the pinned Nixpkgs and the same Socle revision as the test binary.
The Socle source must include its lock. The fixture store at `/nix/store` must hold the locked inputs and Darwin build
dependencies. Use a runner that can build in that store without changing host configuration or permissions.

Build `build/test_src` with `./build/socletool test` from the disposable checkout.
Set `nix_bin` to the directory that contains Nix. Set `nixpkgs_source` and `socle_source` to the absolute fixture paths.
Run just the package check with a clean environment:

```sh
env -i PATH="$nix_bin:/usr/bin:/bin" \
  SOCLE_FIXTURE_NIXPKGS="$nixpkgs_source" SOCLE_FIXTURE_SOCLE="$socle_source" \
  FORMULA_TEST_FILTER=home_manager_build_on_apple_silicon ./build/test_src
```

Require `PASS 1 FAIL 0 TOTAL 1`. The test creates a temporary home, temp directory and managed Git checkout.
Socle locks the inputs, evaluates the pending draft and builds the Home Manager package without linking it.
The test checks the evaluated platform and home identity, the package revision, and the pending draft.
It never invokes activation. If Nix or either input is missing, the opt-in check fails before it builds.

## Driving the window

A debug build (`socletool build`) serves Trame's DevTools endpoint when `TRAME_DEVTOOLS=<port>` is set, also
with `--headless`. `trame cdp` of Trame then clicks, types and takes pictures:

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

The Flathub mark is from the Flathub team's
[mini logo](https://github.com/flathub/website/blob/main/frontend/public/img/logo/flathub-logo-mini.svg).
Its SVG declares [CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). The 128-pixel copy adds a
neutral background under the same licence and identifies the Flathub service.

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
