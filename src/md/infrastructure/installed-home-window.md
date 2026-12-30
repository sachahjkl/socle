# Installed Home window test

The standard workflow checks the signed disk image on a GitHub-hosted Mac without Nix. The opt-in installed Home
window job uses that image and proves that a private installation opens a trusted, evaluated Home Manager draft
in Overview. It requires the readiness marker from
[the loaded Home window](../features/home-window.md) as well as Trame's visible frame and clean process exit.
The capture is kept for inspection of the heading and pending settings bar.
Both jobs use Trame's direct Metal renderer. A visible startup window alone cannot establish that Home Manager evaluated the draft.

Only a disposable, offline Apple Silicon runner can use either real fixture. Its administrator provisions the
inputs, an unprivileged fixture login and a private store at the real `/nix/store`. A rooted local store keeps
`/nix/store` as its logical path, and Darwin cannot build in it. A different logical path also invalidates the
prepared closures. The fixtures refuse a daemon socket, a missing store marker, and ambiguous input paths.
An explicit environment value attests to runner isolation. It does not prove isolation.
Each fixture Nix invocation uses the explicit local store, a clean environment and a network-denying sandbox.
The tool supplies the same policy for preparation and Overview. The window disables builds and import from
derivation. Neither check activates a configuration.

The tool mounts the disk image read-only and copies the signed app to a private location. It detaches the image
before launch. If detach fails, the test fails and keeps any directory that is still mounted.

The fixture test owns the managed checkout and pending draft. It records the disposable login and host
because the real bundle checks both. The tool launches the fixture test with a clean environment and checks its
single-test result. It passes only fixture selectors through Launch Services. Trame protects the system and Nix
configuration variables, so the app sets the private environment during startup. The tool also passes the revision
computed from the pending system layer and the home layer.
The installed check runs only on explicit request. Keep its capture on the disposable runner.
The ready frame must show the expected evaluated revision and report that the base feature is disabled.
Checking only the host can accept an evaluation of the committed settings.
