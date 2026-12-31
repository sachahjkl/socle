# Targets

socle drives a whole NixOS machine, or only Nix on another system. The stakes differ, so a **target** names what socle
manages, and each target keeps the same model: layers of data, features, a review, versions to go back to.

| Target | Where | What socle manages | Who applies | Folder |
|---|---|---|---|---|
| **System** | NixOS | the whole machine: boot, hardware, services, people, apps | the helper, as root | `/etc/socle` |
| **Home** | Nix on any Linux, or macOS | one person's apps, shell, settings and services, through Home Manager | the person | `~/.config/socle` |

A NixOS machine has both: the system target, and a home target for each person who wants one.

## Home on macOS

The Apple Silicon program uses Trame's AppKit window and Metal renderer. It opens only local Home Manager
configurations for the current account and records `aarch64-darwin` in each new home layer. A named folder for
NixOS, Linux or another account must fail before Socle evaluates its flake.
Opening a different folder requires confirmation before Nix can read its dependencies or custom modules. The folder
must contain the generated flake, its two base inputs and a lock. A deliberate command-line launch can confirm this
trust for the named folder. Reload reads from disk and keeps the selected folder.

Finder does not load shell profiles. Resolve Nix on a worker from the Nix profile locations and absolute PATH
entries. Run the selected binary with fixed arguments. Enable flakes for those commands without changing Nix
configuration. If Nix is absent, give the prerequisite before offering to create a folder.
Distinguish the requirements in the missing-Nix screen and failed requests. Socle can use an existing Nix
installation on macOS 13. The installer in the linked Nix guide requires macOS 14 or later.

The review builds an activation package from tracked settings, with no change to the lock or Git index.
Finder can reveal the result. The build leaves the draft pending and never runs the package. History prefers the
Home Manager profile under the person's state directory. A custom XDG state directory still permits the legacy
per-user profile when there is no current profile in that directory. Offline fixtures skip history entirely.
The person uses Terminal to apply or return to a generation.

Creating a home uses a new folder. Publish it only after Git records its initial files in a temporary sibling
folder. Resolve and record the first `flake.lock` there so Discard has the same baseline for settings and inputs.
If locking fails, the destination stays absent. An existing managed home keeps its platform and account.
The gallery selects built-in templates. A local import reads only `template.json` and `layer.json`, with no Nix
evaluation of the template folder. It merges settings into the draft and can select a built-in home parent.
Review and Discard use the same draft as an edit from a form. Export saves the draft's shareable settings and
built-in parent; it omits identity, account settings and custom Nix. It publishes a new folder without replacement.

The installed app check without Nix is separate from the loaded-window check with real Nix and a private home.
The loaded-window check requires readiness from the rendered Overview.
See [Installed Home window](../infrastructure/installed-home-window.md).

The real build check is separate and opt-in. It needs Apple Silicon, a dedicated local Nix store and the local fixture
inputs. It creates a new managed home and lock through the same code as the window. It evaluates a pending draft
and checks that its revision reaches the Home Manager activation package. It runs with a temporary home and checkout.
It never starts the window or reads Home Manager profiles. It uses the same offline store policy as the window check.
See [Development](../../../docs/development.md#home-manager-build-check).

## One library, one model per target

- Each target is a module system: NixOS for the system, Home Manager for a home. The layers, the priorities, the
  features and `socle.ui` work the same way in both, because both are the same kind of module system.
- A feature exists for the targets where it means something. "Printing" is a system feature only; "Shell" and "Look"
  exist for both; "Apps" exists for both and writes `environment.systemPackages` or `home.packages`. A page appears
  when its target declares it.
- `socle.lib.configuration` returns `nixosConfigurations.<host>` for each file of `socle/hosts/`, and
  `homeConfigurations."<person>@<host>"` for each file of `socle/homes/`.

## What changes with the stakes

- **Root.** A home needs no root: no helper, no polkit. On Linux, Socle runs Home Manager's activation as the person.
- **Try and keep.** A broken home does not take the screen or the network away: a home applies at once, and its
  previous generation stays one click away. The countdown is for the system only.
- **Templates.** A template says its target. A home template ("A developer's terminal", "A designer's apps") starts a
  home on any system with Nix.

## The start

At start, socle reads what it runs on, on a worker (source.fm, `load_work`):

1. No folder named and `/etc/NIXOS` exists: the system target, `/etc/socle`. `socle --home` opens the person's home on
   NixOS too.
2. No folder named, no NixOS: a home, `~/.config/socle`. Without one, the start page offers the home templates and
   writes the folder as the person (home.fm).
3. A folder named (`--folder`): its layers say its target (`socle/hosts` or `socle/homes`).
4. No Nix: the macOS program reports the missing prerequisite. Installing Nix for the person remains future work
   (ROADMAP.md).

## As built

- The modules: `nix/shared` holds what both targets declare (the pages, the identity, the apps' options);
  `nix/modules` is the system's, `nix/home` the home's. A home's apps go to `home.packages`; its pages are Home
  Manager's own options (Shell, Development) and its base's tools.
- A home's own layer is `socle/homes/<person>@<host>.json`, Home Manager's way of naming a home: `home.username`,
  `home.homeDirectory`, `home.stateVersion`. A new home records socle's Home Manager release. Updating inputs keeps
  that state version. The window evaluates `socleInfo."<person>@<host>"`, quoted for its `@`.
- The apply of a home builds `homeConfigurations."<name>".activationPackage`. On Linux it runs `activate` as the person:
  no helper, no countdown, no "at the next start". Its versions are Home Manager's profile, in
  `~/.local/state/nix/profiles` (or `/nix/var/nix/profiles/per-user/<person>`); each holds `socle-revision`, as a
  system's does, so the history joins them to the folder's commits the same way.
- Free space of a home runs as the person (`nix-env --delete-generations`, `nix-collect-garbage`).
- A template says its target (`nix/templates/default.nix`); the gallery of a configuration lists its target's only.
  `src/demo/gallery.json` holds every template for the installer and the start of a home, which have no folder to
  evaluate yet.
- Tests: `checks.homes` builds tests/home and reads what it holds; `nix build .#tests.home` builds and activates it as
  its person in a virtual machine.

## Refused

- **A system target outside NixOS** (system-manager, nix-darwin) in the first version. They are module systems too, so
  the model fits them; they wait until the two first targets work.
- **Home Manager as a NixOS module only.** A home must also work without NixOS, so socle uses Home Manager on its own
  for every home, NixOS or not: one path, one test.
