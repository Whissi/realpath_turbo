# Releasing realpath_turbo

## Rehearse

1. Set `REALPATH_TURBO_VERSION` in `realpath_turbo.h`. Keep the API version
   in `package.xml` independent. Check the stability fields before making
   a pre-release.
2. Review the changes since the previous tag. The GitHub and PECL notes
   use commit subjects. The source archive includes the full Git log.
3. Open a pull request or run **PHP tests** manually on the intended
   branch. Download the `release-preview` artifact and extract it.
4. Review `notes.md`. In `assets/`, run `sha256sum --check SHA256SUMS`.
   Expect a source tarball, a PECL package and 16 Windows ZIPs.

For a local source build, run `./mkrelease.sh` in a full clone with tags.
To include the tested PECL package, run `ci/test-packages.sh OUTPUT_DIR`
with Podman or set `CONTAINER_ENGINE=docker`.

## Create the draft

After merging, tag the exact commit you want to release. For example,
for version 2.1.0 on an up-to-date master:

```sh
git tag -s v2.1.0 -m 'realpath_turbo 2.1.0'
git push origin refs/tags/v2.1.0
```

The tag push runs the tests again. The package job checks the tag against
the committed header. GitHub Actions verifies the checksums and attests
the build provenance of all 18 archives and `SHA256SUMS`. The draft job
requires a successful attestation, downloads the same artifact by ID and
checks that the tag still points to the tested commit. Pull requests and
manual runs can only create previews.

## Publish

Review the draft and its attachments on GitHub. Include the leading
`v` in the Windows ZIP and DLL names, matching the tag used by PIE.
Mark release candidates as pre-releases. If an upload failed, inspect the
draft for missing files before retrying. The workflow never overwrites
an existing release.

Publish the draft manually. With immutable releases enabled, publication
locks the tag and assets. Enable this once in the repository settings
before publishing if you want that protection.

Register the package on Packagist once and configure automatic updates.
A pushed tag may appear there before the Windows ZIPs become public.
After publication, verify the release with PIE on Unix and Windows.

## Verify a download

With the GitHub CLI, verify the downloaded checksum manifest against the
release tag. From a directory containing all the archives, check their
contents against that manifest.

```sh
gh attestation verify SHA256SUMS --repo Whissi/realpath_turbo --source-ref refs/tags/v2.1.0
sha256sum --check SHA256SUMS
```

For a single download, replace `SHA256SUMS` in the first command with
the archive filename. If immutable releases are enabled, GitHub also
creates a release attestation at publication. Verify it separately with
`gh release verify v2.1.0 --repo Whissi/realpath_turbo`.
