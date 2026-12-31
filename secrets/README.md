# Update signing key

`production.yaml` holds the encrypted `UPDATE_SIGNING_KEY` for Socle.
SOPS uses the maintainer's age recipient from [`.sops.yaml`](../.sops.yaml).
Keep the age identity outside the repository.

GitHub Actions uses the matching repository secret to sign the update manifest.
The application and `socletool` read the [public key](../assets/update-public-key.txt) at build time.
Before restoring the secret, verify that the recovered seed produces the same public key.
Replacing the key pair prevents installed copies from verifying new updates.

See the [release checks](../docs/development.md).
