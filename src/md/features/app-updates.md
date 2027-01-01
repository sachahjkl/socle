# Socle app updates

The Apple Silicon disk image installs the Socle application. The app checks its own stable GitHub release feed.
It can replace only the running installed app bundle. Home Manager inputs and generations, NixOS inputs and
generations, live images and services have separate update paths.

The app's update settings remain available without a managed home or Nix. The check, install and restart controls
use Trame's update state. A completed install keeps the current session open until the user restarts Socle.
If a manual check fails while an earlier offer is still available, show the error beside that offer.
Use Trame's notice for the missing error. Leave errors already included in the status or reported by the controls
in their existing place.

Trame owns update policy and bundle placement. Start its update controller on the startup worker. In the frame,
read the latest status and publish the policy after the settings page so a change applies in the same frame.
Policy publication uses a reserved submission. It can turn automatic updates off even when ordinary work fills the
queue. Publishing the policy and offering the preference write take no mutex, heap allocation or system call.
Show a refused write in the window from existing toast storage.

Socle owns the preference file. Keep one write job in flight. Until it takes the pending choice, a new choice
replaces the old one. Compare the chosen value with the last confirmed value before writing. A reset that cancels
the first edit leaves an absent file absent. Before replacing the file, read a fresh copy. Keep foreign keys
and their removals. A read, parse or serialization failure stops the write and preserves the previous file.
Report a refused submission once per edit and schedule no timer.

Close admission on the interface thread. A queued preference job that has not taken its choice skips the write.
The first shutdown worker saves the draft and latest preference before stopping Trame or joining other chores.
When a discard is pending, the worker saves the preference before it waits for Git.
If an earlier preference write is in progress, let it finish before replacing its result. Reading an error
does not confirm a write. A failed sync can follow a visible replacement.
In that case, the next save reads the visible file and still confirms the requested value with a successful write.

Restart completes the usual shutdown before Launch Services opens the installed bundle. The final draft and
preference results decide whether to restart. Dismissing an earlier save error does not change those results.
A successful retry or a successful Git discard clears the corresponding save requirement. If a necessary
save fails, finish closing and report that Socle did not restart. Report a refused shutdown worker separately.
The relaunch has its own deadline. Release its copied arguments even when no launch takes place.
The relaunch keeps the current managed folder and any explicit `--light` and valid `--size` options.
It uses the same window option parser as startup and passes the last valid size.
The relaunch does not carry trust, configuration actions or test arguments into the new process.
Shutdown detaches updater notifications before closing the host. Development builds without a configured
product key and isolated fixtures do not start an updater.

The saturation test uses the real Update Settings controls in a frame. While the ordinary queue is full,
it checks that a manual request is admitted and that automatic installation can turn on and off.
It also checks refusal feedback and the visibility of an error beside an installable offer.

The application and release tool embed the same public key. An empty public key file allows local builds before
provisioning. The release rejects an absent or invalid key. The release signing step alone receives the private key.
Keep an encrypted recovery copy in `secrets/production.yaml` for the maintainer's age recipient.
The repository secret and the recovery copy must both match the embedded public key.
The release signs the disk image selected by the existing Darwin provenance check. Linux images retain their
own checksum file. The signed manifest and signature travel with the disk image in the same GitHub release.
