# Everyday use

## The window

- **The bar at the top** names the machine and the version that runs. The search box opens **All settings**.
- **The pages on the left** each show a part of the system. Socle's own pages (Apps, People, Desktop) come first, then
  a page for each part that the system declares (Hardware, Sound, Network, Printing, Gaming, Sharing, Start and
  power), then **Updates**, **History**, **Templates** and **All settings**.
- **The bar at the bottom** shows only while changes wait: how many, **Discard**, and **Review and apply**.

## A change

Every control saves its change at once. There is no Save button. A dot beside a setting marks a change that is not
applied yet, and **Back to the template** removes your value so that the template's shows again.

After each change, Socle checks that the system still evaluates. When it does not, the dot in the bottom bar turns
red, and the review shows Nix's words.

**Discard** removes every change since the last applied version, with any template link or update of the sources.

## Apps

Open **Flathub** to install and update Flatpak apps through Bazaar. Those apps update separately and stay when
you return to an earlier system version. System-wide installations can ask for an administrator's password.
**Turn off** removes the store and Flatpak integration after the next apply. Apps and their data stay on disk.
Turn it on again to use them. Apps you add below the store in socle belong to the system configuration.

The **Atelier** section under **For everyone** offers nine Froment Software apps. Paravent adds all nine by
default. Click **Remove** to exclude one from your system. You can add Atelier apps on other desktops too.

- The search also covers every package of Nixpkgs (more than 100,000).
- **For everyone** installs an app for every account. A person's name installs it for that person only.
- An app whose licence is not free says **Not free**. You accept its licence when you add it.
- The app logos identify their owners' products. Open **About → App icon notices** for the sources and known licences.

## Paravent

Choose **Paravent** on the Desktop page to use it with your current template. Use **Dark GTK theme** to set the
initial theme of its GTK apps. Change the shell appearance and screen saver in Paravent's Control Panel.
Paravent's log-on screen does not support automatic login. When the system has several accounts, greetd asks
for the login in a text prompt.

## People

Each account, and whether it administers the machine. **Add a person** creates an account with no password: its owner
sets one at the first login, or an administrator sets it with `passwd`.

## Review and apply

1. **Review and apply** lists every change in words.
   Select **Compare settings** to compare the last applied version of `socle/system.json` with the draft.
   **Unified** marks removed lines with `-` and added lines with `+`.
   **Side by side** shows the saved settings on the left and the draft on the right.
   Press **Tab** to focus the comparison. Use **↑** and **↓** to move between lines.
   Use **←** and **→** to choose a side. Press **Esc** to return to the list.
   The comparison stays on this computer. It does not change any settings.
   Source updates appear in the list even when the settings are identical.
2. Choose when:
   - **Now, on trial**: the new version runs at once. A dialog counts down from 60 seconds. **Keep** keeps it; **Go
     back now**, or no answer, runs the version before again.
   - **At the next start**: the new version waits for the next start of the machine. Choose it when the desktop
     changes, because the session closes. Socle suggests it then.
3. **Prepare and apply** downloads and builds. The bottom bar shows the progress. An administrator's password is
   asked once, then not again for five minutes.

During a build or after a failure, open **Details** to read the last 4,000 lines in order.
Click a line to pause scrolling. Hold **Shift** and click another line to select a range.
Press **Ctrl+A** to select all retained lines. Press **Ctrl+C** to copy the selection.
Press **End** to follow new lines again.

When a version is kept, Socle records it in its folder's git history, with the review's words as its message.

## History

Every version of the system, the newest first, with the changes that made it. **Go back to it** runs an earlier
version with the same try and keep: nothing is built. A version made by `nixos-rebuild` or another tool says so.

When there are more versions than **Start and power** keeps (ten unless you change it), **Free space** removes the
older ones and gives back their disk space. A weekly clean does the same by itself.

## Updates

**Look for updates** moves the software catalogue (Nixpkgs) and Socle forward. The update is a change like the others:
review it, apply it, keep it or go back.

## All settings

Every option of NixOS (or of Home Manager, for a home), with search. Each option shows its value and **who sets it**:

1. **This machine**: its own layer, written by the install or the takeover (its disk, language, accounts' passwords).
2. **You**: your changes.
3. **The template**.
4. **NixOS and its modules**: the default.

The first that sets a value wins.
