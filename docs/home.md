# A home with Home Manager

On a Linux that is not NixOS, Socle manages your **home**: your own apps, your shell and your tools, through
[Home Manager](https://github.com/nix-community/home-manager). Nothing outside your account changes, and no
administrator's password is asked. For Apple Silicon, see [On macOS](#on-macos).

## What you need

- [Nix](https://nixos.org/download/) with flakes on. We recommend [Determinate Nix](https://docs.determinate.systems/).
- A graphical session (Wayland or X11) for the window.

On NixOS, a home works too: start Socle with `socle --home`.

## 1. Open Socle

```sh
nix run github:sachahjkl/socle
```

On a Linux that is not NixOS, Socle opens your home. The first time, it offers two templates:

- **A developer's terminal**: Git and GitHub's tool, a prompt (Starship), direnv, fzf, zoxide, ripgrep, fd, bat, jq,
  just.
- **Just my apps**: your apps and Socle, nothing else.

Click **Start my home**. Socle writes `~/.config/socle`, a folder in git. Nothing changes yet.

## 2. Change it

- **Apps**: add any package of Nixpkgs. The search covers all of them.
- **Shell**: bash, zsh or fish, a prompt, direnv, fzf, zoxide.
- **Development**: Git, GitHub's tool, Helix, Neovim, VS Code.
- **Tools**: nh and nix-output-monitor.
- **All settings**: every option of Home Manager, with search.

## 3. Apply

Click **Review and apply**, then **Prepare and apply**. A home applies at once: there is no trial and no countdown,
because a broken home does not take the screen or the network away. Each version stays in **History**, and **Go back
to it** runs one again.

Your apps are then in `~/.nix-profile/bin`. Open a new terminal, or log in again, to see them on your path.

## Without the window

The folder is a plain Home Manager flake, and the home has Home Manager's command. From a terminal:

```sh
home-manager switch --flake ~/.config/socle
```

It takes the home of `<you>@<this computer>`, the one that Socle wrote.

## On macOS

On Mac, Socle manages Home Manager only. Use Apple Silicon and macOS 13 or later with working Nix and Git.
If you need to install Nix, the current [Nix installer](https://nixos.org/download/#nix-install-macos) requires
macOS 14 or later.

1. Get the public DMG and its SHA-256 file from the [download page](https://socle.froment.software/#download).
2. To check the download, put both files in the same folder and run `shasum -a 256 -c socle-<version>-macos-arm64.dmg.sha256`
   there. Replace `<version>` with the version in the file name.
3. Open the DMG and drag Socle to Applications.

Apple has not notarized this locally signed app. macOS can block the first launch.
For local builds and CI development artifacts, see [Development](development.md#apple-silicon-macos).

To update the installed app, choose **Help → Socle Updates**. Select **Check now**, then install the offered version.
You can turn on automatic app updates. Select **Restart now** when you are ready to use the new version.
The **Updates** page for your Home Manager configuration still manages its inputs.

Start a managed home in `~/.config/socle`. To open another managed home, choose **File → Open Home Configuration…**
or **File → Open flake.nix…**. Confirm only a folder whose inputs and custom Nix you trust.

Edit your draft and select **Review and build**, then **Build package**. In Overview, copy the package path or
select **Show package in Finder**. To apply the package, run its `activate` script as your account in Terminal.
Use **File → Reload Configuration** to refresh History. Use Home Manager in Terminal to return to a generation.
History looks for Home Manager's profile under `$XDG_STATE_HOME/nix/profiles` or `~/.local/state/nix/profiles`.
If that profile is absent, Socle reads your legacy profile under `/nix/var/nix/profiles/per-user`.

In Templates, export your portable settings to a new folder. Import that folder into another managed draft and
review the merged settings before building.
