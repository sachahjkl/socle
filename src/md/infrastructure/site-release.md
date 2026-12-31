# Site release

The site points to one public, stable GitHub release. The changelog supplies the version for both layouts. Pages
keeps the previous deployment while the latest stable release is older. Once GitHub reports the expected version,
Pages requires the tag to name the last commit that changed the changelog.

The two Linux ISOs keep a shared `SHA256SUMS`. The Apple Silicon disk image has a separate checksum so the Linux
verification still works on its own. Version 0.17.1 was the last release without a signed Mac update manifest.
Pages accepts its original five files. The publication workflow accepts only later versions and requires the
manifest and its signature. Pages requires the exact asset set and versioned public URLs. It checks the disk image with HEAD
and checks the small checksum and manifest files against the release metadata instead of downloading the images.
It verifies that the signed manifest names the same disk image, version, size and digest as the release.
These requests need no credentials. Only the metadata step uses a GitHub token.

The release tool prepares the commit and annotated tag locally. Publish the commit on master first.
Only push the tag once branch CI and the Apple Silicon run pass for the exact release commit.
Publishing both refs at once can start Release before the required disk image exists.

Starting with 0.17.1, the release uses the verified Darwin artifact from the exact master push for the release
commit. The annotated tag object and the commit it names have different SHAs. The tag and the source version
must agree, and the Darwin run must use the peeled commit. A failed or pending run cannot supply a download.
An expired artifact cannot supply a download either. The release stays private while GitHub uploads its files.
Manual Release runs rehearse the Linux images and notes. They do not publish or select a Darwin artifact.

Trame generates both layouts from the same source. Pages checks both generated pages before it uploads them.
Pages checks the download URLs by role in the modern chooser and its classic links. It also checks both checksum
links. The standalone Mac link deliberately repeats the chooser URL; it cannot replace a missing or wrong choice.

Trame supplies the English origin credit and its decorative French flag. The modern and classic pages inherit it
from the shared footer. Docs builds a separate footer for its source link and uses the same credit once.

The Mac download serves Home Manager users. The page gives the working Nix and Git requirements and explains
the first-launch limit of local signing. CI development artifacts remain separate from the public download.
See the [macOS installation guide](../../../docs/home.md#on-macos).

The download chooser lists the Mac app and the two NixOS ISOs from one Trame download list. Linux gets the
Desktop ISO shortcut. Windows and unknown systems get the chooser because socle has no published build for them.
The native disclosure works without JavaScript. The classic page turns the same entries into plain links.
Both layouts keep the Mac install details and checksums outside the chooser. The Mac download and its checksum
also stay paired in the Mac section for direct access and the release page check.
