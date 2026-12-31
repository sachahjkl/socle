# Distribution notices

The application has one `THIRD-PARTY-NOTICES` file for all of its supported systems. Socletool passes its build
project to Trame's notice generator so the native dependencies follow the same systems and features as the build.

The generator reads the desktop artwork notices and the popular app icon inventory directly. Keeping the original
inventory preserves the distinction between an embedded icon, an omitted icon, and a project licence. An attribution
does not grant distribution rights for the artwork.

The Apple Silicon app embeds Socle's own artwork. Installer images, desktop previews, service marks and app
icon sheets are Linux artwork. Select the picture table at compile time so the Apple Silicon object never contains
those files. The picture worker skips empty entries and builds the logo catalogues on Linux.
The Home Apps page keeps the same lists and shows letter tiles when it has no app sheet. Home templates use
their Lucide icons when desktop previews are absent. The notices still cover the union of both builds.

The standard project check compares the generated file with the checked-in copy. The Apple Silicon packager takes
the file from the application root and seals it in the app bundle with `LICENSE`. Trame treats both input files
as optional. Socle requires both before packaging so Trame also checks them in the signed installation copy.
Darwin CI checks the signature and both files again on the final read-only image before retaining it.
See [the distribution checks](../../../docs/development.md#third-party-notices).
