<p align="center"><img src="assets/logo_128.png" width="96" alt="socle logo"></p>

<h1 align="center">socle</h1>

<p align="center"><b>NixOS configuration</b></p>

<p align="center">
<a href="https://socle.froment.software/"><img src="https://img.shields.io/badge/site-socle.froment.software-5277c3" alt="site"></a>
<a href="LICENSE"><img src="https://img.shields.io/badge/licence-MIT-555" alt="MIT"></a>
</p>

socle installs a computer from a template (a family desktop, a gaming machine, a developer's workstation, a home
server), then runs it: apps, users, desktop, hardware, services and updates, each on a page of plain settings. Every
change is reviewed before it applies, and every earlier state stays one click away. Make a template of your own
system, extend someone else's, and share it. The Paravent template includes Firefox and nine Atelier apps.

Under the hood, socle owns a NixOS configuration, or a Home Manager configuration on any other system with Nix. It
writes data, never Nix code, so the configuration stays a plain flake: you can read it, keep it in git, and build it
without socle. socle's live images boot into its installer and install a NixOS with sane defaults: Determinate Nix,
nh, nix-output-monitor.

[![The film: socle in one minute](site/img/film.jpg)](https://socle.froment.software/#film)

One small native program, written in [Formula](https://github.com/sachahjkl/formula) on
[Trame](https://github.com/sachahjkl/trame).

## Status

Early. socle reads, changes, builds and switches a real NixOS system. It has not run on many machines yet: try it in
its virtual machine first, where every change you apply is real but stays inside the machine.

```sh
nix run github:sachahjkl/socle#vm      # a NixOS that socle manages, its window open (password: socle)
nix run github:sachahjkl/socle -- --demo   # the window on the demo system: nothing is changed
```

On a NixOS of your own, `socle` offers to take the machine over from a template: it writes `/etc/socle` with your
hardware and your people, and nothing changes until you apply. From then on, the system comes from socle's folder.

On any other Linux with Nix, `nix run github:sachahjkl/socle` manages your home instead: your apps, shell and tools
through Home Manager, in `~/.config/socle`, with no administrator. On NixOS, `socle --home` opens it.

On Apple Silicon, [download Socle for macOS](https://socle.froment.software/#download) for Home Manager.
Use macOS 13 or later with working Nix and Git. The current [Nix installer](https://nixos.org/download/#nix-install-macos)
requires macOS 14 or later. Open the DMG and drag Socle to Applications.
Apple has not notarized this locally signed app. macOS can block the first launch.
See [Home on macOS](docs/home.md#on-macos) to check the download, build a package and apply it from Terminal.

To install NixOS on a computer, start it from one of Socle's Linux-only ISO images in the
[releases](https://github.com/sachahjkl/socle/releases): the Desktop image opens the installer, the Minimal image
gives a console. The installer erases one whole disk, encrypted or not, and needs UEFI and the network. From any NixOS
live image, `nix run github:sachahjkl/socle -- install` opens the same installer.

**[The documentation](https://socle.froment.software/docs/)** starts with
[Getting started](https://socle.froment.software/docs/getting-started/) and tells each way in, step by step.
[ROADMAP.md](ROADMAP.md) gives the plan, [src/md](src/md/README.md) the design.

## Build

[docs/development.md](docs/development.md).

## License

MIT.
