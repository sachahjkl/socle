# Apps

## The index

The search needs the names, versions and descriptions of every package of the locked Nixpkgs, about 120 000. A
`nix search` evaluates Nixpkgs at each query: tens of seconds. socle keeps an index per revision of Nixpkgs, in
`~/.cache/socle/index/<revision>`.

1. The channels publish `packages.json.br` for each of their revisions. socle downloads the one of the locked
   revision.
2. If the lock points at a revision that no channel published, the catalogue worker builds the index with one
   evaluation of Nixpkgs, once.

The worker loads the index in memory and answers each query (name, then description) with the first 200 results. The
window shows the old index until a new one is ready.

## The system and a person

- An app for every person is `socle.packages.<name> = true` (into `environment.systemPackages`).
- An app for one person is `socle.people.<name>.packages.<name> = true` (into `users.users.<name>.packages`).
- Both are sets keyed by name: the person can remove an app that the template added.
- A nested Nixpkgs attribute is one key of the set. For example, `nodePackages.typescript` stays one JSON key.
  Nix resolves its components when it selects the package.

## Free or not

A package whose licence is not free shows "Not free". Its addition also sets `socle.unfree.<name> = true`, which the
library gives to `nixpkgs.config.allowUnfreePredicate`. There is no global "allow every non-free package": the person
sees each one. With no accepted licences, omit the predicate entirely. A conditional value inside the
Nixpkgs configuration can leave a declared option without a value.

## What the page shows first

The index does not say which package has a window. The first view is a list of popular apps that socle's library
keeps, with icons and categories ("Internet", "Office", "Graphics", "Games"). The search covers every package.

The popular list also names each app's icon source. The build tool takes the public AppStream icon or the
project's own artwork and writes one embedded sheet with a source and licence record. It records restrictions
instead of embedding a prohibited logo. The window uses the same picture for an app in search and in the
installer. Other results get a letter so drawing and installing can work without a connection. Decode the sheet
once on a worker; never fetch or decode it during search or scrolling.

## Atelier

Atelier is a group of nine system apps, each with its own flake package and boolean option. Paravent enables the
options by default. A person's layer can turn any of them off, and another desktop can turn any of them on.
Atelier is the name of the group and links to the showcase. There is no separate Atelier package or private
package catalogue.

`assets/atelier.json` is the list for Nix and the window. A name identifies the option and its flake input.
Each logo selects a cell of one embedded image. The Nix module declares options and resolves packages from the
same entries. It reports an unavailable package before any build. The desktop module alone assigns session roles.

## Refused

- **A guess of the graphical packages** from names or dependencies: wrong too often.
- **`nix-env -i` or `nix profile`**: imperative, outside the configuration, lost by the next template change.

## Flathub

The installer offers Flathub in the Apps step when a template has a desktop. The person's layer records the choice. The
option's default is off so existing configurations do not change. The terminal installer uses the same
template defaults.

The installer presents the store with a few examples from the embedded app pictures. The examples describe what
the store offers. They do not select apps to install.

Bazaar manages Flatpak apps and has no NixOS update controls. Use the same store on every desktop. Exclude the
stores that the GNOME, Plasma and COSMIC modules can add. Those stores do not give one set of instructions across
the four desktops. Bazaar is in Nixpkgs and is cached, including its GTK and WebKit dependencies.

Ship Flathub's signed repository description with the system. Flatpak adds the remote from that local file on
first use, even offline. Do not fetch a key or register the remote in a boot service. A timer refreshes the
system's Flatpak apps without blocking boot. Flatpak still applies its own system permissions.

Store apps live in Flatpak's own state. They update separately and do not roll back with a NixOS generation.
Turning off the option takes the store and managed Flatpak integration out of the system, leaving the installed
apps and data on disk. Apps added on the socle page are Nix packages in the configuration.
The store opens only when Bazaar is present in the running system. A draft can request the store before that.
