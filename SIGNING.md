# HefftorLinux release verification

The release key fingerprint is `35AB D7EA DC13 A363 0E01 D79D 39B7 43A3 7E64 2A43`.
Check it independently before importing hefftor.asc. Download your ISO and its matching .sig file.

```sh
gpg --show-keys --fingerprint hefftor.asc
gpg --import hefftor.asc
gpg --verify "$iso.sig" "$iso"
```

Set `iso` to the full filename first. A valid release signature proves the file came from the holder of the signing key. The 14 and 15 December 2026 original releases were signed retrospectively after a full hash comparison. They retain the original package trust settings until migrated.
