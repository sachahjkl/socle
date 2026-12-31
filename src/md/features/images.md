# socle's images and base

socle is also a NixOS distribution with opinions: live images that boot into socle's installer, and a base that every
system installed by socle starts from.

## The images

The NixOS installer sets the live image's state version. The installed system keeps its own default because
its persistent data can outlive several NixOS releases.
Both images use Nixpkgs 26.11. Fresh installations record 26.11 regardless of which live image starts socle.

socle's flake builds live images (`nix/images.nix`, `nix build .#iso-desktop` and `.#iso-minimal`), on NixOS's own
live image:

- **Desktop**: greetd starts a kiosk session of sway, and sway opens `socle install` full screen
  ([installer.md](installer.md)). When the window closes, the session ends and greetd opens it again.
- **Minimal**: a console. Its login screen says how to run `socle install --disk=...`, for servers and installs over
  SSH.

Each image carries socle's base (Determinate Nix, nh, nix-output-monitor) and what the installer runs (git, mkpasswd,
nixos-facter), and NetworkManager for the Wi-Fi. bootvine is off on the images: they start from their own boot
loader.

### Publication

`socletool ship` runs the project checks before it commits. A manual Release run checks the selected
revision without publication rights. Only a stable tag push can publish. Its version must match the
sources, and CI must pass on the same commit on master.

The build checks both image names and sizes, their checksums and the version's changelog section.
A separate job verifies the transferred files and the remote tag before creating the release once.
It cannot replace published images. A retry must leave existing downloads and their checksums intact.

Pages keeps the public `releases/latest` links. A push can put the new notes on master before Release publishes
the images. While GitHub still reports an older stable version, Pages keeps the current site.
A successful Release tag run in this repository triggers Pages again. Pages uses master, not the tag checkout.

The latest stable release must match the newest changelog version. Its tag must resolve to the last commit that
changed `CHANGELOG.md`. A later documentation commit can pass this check without a new release.
The read-only check compares the two published ISO names, sizes and GitHub digests with `SHA256SUMS`.
It downloads and verifies only `SHA256SUMS`, because Release has already checked the ISO contents.
Invalid release data stops publication. The deploy job checks the current master commit again before deploying
an artifact, including when a maintainer reruns only that job.

### Choices

- **Every managed system uses the Froment cache.** socle itself is not in Nixpkgs' cache: without ours, each update of
  it compiles the program and its compiler. The images and the installer use the same address and key. The price: these
  systems trust what the cache's key signs. Refused: the cache only with Paravent or an Atelier app, which left the
  other desktops to compile.

- **sway, not cage.** The installer's keyboard choice changes the live session's keyboard at once (`swaymsg input`):
  what a person types in the installer is what the installed machine reads. cage cannot change it.
- **No password for the live user.** A polkit rule lets the user `nixos` run socle's helper without one, as sudo does
  on every NixOS live image.
- **Under 2 GiB each** (a release's file on GitHub): the kiosk has no speech service and no portal, and socle's
  program does not keep its compiler's paths (the package removes them; `disallowedReferences` keeps them out).
- **The console installer has no window libraries.** The Minimal image uses `packages.socle-console`.
  Its RUNPATH omits Mesa, Vulkan, Wayland and desktop D-Bus. Removing desktop D-Bus also removes its X11 dependency.
  `disallowedRequisites` checks the console closure. The build runs `socle version` to check the loader.
  NixOS packages such as PAM still bring X11 libraries into the live system.
- **No copy of nixpkgs on either image** (the channel and the registry's pin, 197 MiB, 41 MB of the file). The installer
  reads its inputs from the network, as the system it installs does (`NIXPKGS_URL`). `tests.install` and `tests.image`
  prove it. Both images still carry, and these changes do not cut: the firmware (825 MiB, already compressed) and the
  Python of `cifs-utils` (128 MiB).

### Tests

- `nix build .#tests.image` boots the Desktop ISO on UEFI. The same installer must own the focused sway window
  through the screenshot, a keyboard layout change and the helper's refusal of an invalid folder.
  Sway can focus a window before the first controls appear. Wait for Welcome and the open language list
  before choosing the second entry. F4 can open the list again if focus changed during the first frame.
  Sway must report the new layout. This proves that the installer handled input and applied the choice.
  Greetd can replace a crashed installer before the first window check. The test also checks the boot journal
  for socle traps and core dumps, including those from earlier sessions.
- `nix build .#tests.install` installs a folder on an empty disk and starts the result (installer.md).

## The base

The base is the feature `socle.base`, on in every template of socle. A person can turn each part off on the page
"Start and power".

- **Determinate Nix** in place of Nix from Nixpkgs: flakes on, a daemon that recovers by itself, fast lazy trees.
  Its telemetry is off.
- **nh**, set to `/etc/socle`: a person who prefers the terminal runs `nh os switch` on the same folder. nh's
  cleaning is the same as socle's "Free space", with the same limits.
- **nix-output-monitor**: the terminal shows a build as a tree of what downloads and what builds. `socle apply` in a
  terminal pipes its build's log through it.
- **bootvine** ([codeberg.org/wvhulle/bootvine](https://codeberg.org/wvhulle/bootvine)) in place of Plymouth: the
  start and the shutdown show a live tree of systemd's jobs, from the initrd to the desktop, and bootvine asks the
  disk's passphrase itself. A start that fails says which unit and why, where a splash screen hides it.
- Automatic store optimisation, a weekly clean of old versions beyond the last ten, the documentation caches off.

## Why opinions

A person who chose socle chose not to decide these things. The base removes the choices that every new NixOS user
makes alone and often gets wrong: flakes off, a store that grows without end, no readable build output, a start that
hides its errors behind a splash. Each part
stays a setting, so an expert can turn it off.

## The terminal

socle has a command line (trame:cli) with the same pipeline as the window, for SSH and for scripts: `socle status`,
`socle apply [--boot]`, `socle back <version>`, `socle install`. In a terminal, the countdown of a try is a prompt
("Keep? [y/N] 42 s").
