# HefftorLinux release verification

The release key fingerprint is `35AB D7EA DC13 A363 0E01 D79D 39B7 43A3 7E64 2A43`.
Check it independently before importing hefftor.asc. Download your ISO and its matching .sig file.

```sh
gpg --show-keys --fingerprint hefftor.asc
gpg --import hefftor.asc
gpg --verify "$iso.sig" "$iso"
```

Set `iso` to the full filename first. A valid release signature proves the file came from the holder of the signing key. The 14 and 15 December 2026 original releases were signed retrospectively after a full hash comparison. They retain the original package trust settings until migrated.

## Migrate an existing December installation

Back up the system first. From an installed system with the original three Hefftor repositories, verify the public key fingerprint above and review migrate-signed.sh. Run `sudo bash migrate-signed.sh` from the checkout. It backs up the two pacman configuration files, locally signs the verified public key, requires signed packages and indexes, then performs a full upgrade. If a transaction fails, check the log and backup path before retrying. Custom configurations require a manual review. The old repository tree receives no updates from the signed publisher.
