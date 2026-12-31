# Socle app updates

The Apple Silicon disk image installs the Socle application. The app checks its own stable GitHub release feed.
It can replace only the running installed app bundle. Home Manager inputs and generations, NixOS inputs and
generations, live images and services have separate update paths.

The app's update settings remain available without a managed home or Nix. The check, install and restart controls
use Trame's update state. A completed install keeps the current session open until the user restarts Socle.
Restart drains the usual Home work and saves the pending draft before Launch Services opens the installed bundle.
The relaunch keeps the current managed folder and any explicit `--light` and valid `--size` options.
It uses the same window option parser as startup and passes the last valid size.
The relaunch does not carry trust, configuration actions or test arguments into the new process.
Shutdown detaches updater notifications before closing the host. Development builds without a configured
product key and isolated fixtures do not start an updater.

The application and release tool embed the same public key. An empty public key file allows local builds before
provisioning. The release rejects an absent or invalid key. The release signing step alone receives the private key.
Keep an encrypted recovery copy in `secrets/production.yaml` for the maintainer's age recipient.
The repository secret and the recovery copy must both match the embedded public key.
The release signs the disk image selected by the existing Darwin provenance check. Linux images retain their
own checksum file. The signed manifest and signature travel with the disk image in the same GitHub release.
