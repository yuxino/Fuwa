# Fuwa Release Runbook

Fuwa is maintained for macOS only. A release maintainer produces the universal
archive on a trusted Mac holding Fuwa's stable local signing identity. GitHub
Actions verifies the macOS build, logic and lifecycle tests. The promotion workflow
independently verifies the archive, signs the exact reviewed update package,
and generates the signed Sparkle feed and macOS-only `latest.json`.

Pushing a tag does not publish a Release. Publication is a separate manual
promotion of an already reviewed draft. This runbook applies only to tags that
include the [macOS-only decision](decisions/2026-09-06-macos-only.md). Do not use
it to re-promote historical multi-platform tags or delete their release assets.
The DMG contract applies to tags containing the DMG packaging change. Older
ZIP releases and their signed metadata remain intact. A manual-download DMG
may be added to an older release only by wrapping its exact verified public app.
Never rebuild different code under an existing version or replace its signed feed.

## 1. Freeze the release commit

Start with a clean `main` checkout.

1. Move release notes from `Unreleased` to `## [<public-version>] - YYYY-MM-DD`
   in [CHANGELOG.md](../CHANGELOG.md). Put `### English` first and `### 中文` second.
   Describe the same changes, installation steps, signing status and verification
   limits in both languages.
2. Set the public version and monotonically increasing build number in
   `Resources/Info.plist`. Keep the release notes and tag version aligned.
3. Run the checks from [CI](../.github/workflows/ci.yml), including the strict
   macOS Release build, `FuwaLogicTests`, `swift test`, app-icon validation, shell
   syntax and signing guards, package-output and DMG-layout tests, checksum
   parser tests, update metadata tests and `python3 scripts/test-macos-only.py`.
4. Complete native interactive acceptance for capture, permissions, pause,
   privacy boundaries and updating. Report skipped tests separately. Record the
   Mac architecture and macOS version tested. State any Intel hardware limits
   explicitly in both languages. Preserve the previous release DMG, checksum
   and signature for a manual rollback.

Create and push `v<public-version>` only after the release commit is on `main`.
Require that tag's `CI` workflow to succeed. Windows builds and artifacts are
not part of this release contract.

## 2. Produce the archive on the trusted Mac

```sh
git switch --detach "v<public-version>"
export FUWA_OUTPUT_DIR="$PWD/dist/release-<public-version>"
./scripts/package-app.sh
codesign --verify --deep --strict --verbose=2 "$FUWA_OUTPUT_DIR/Fuwa.app"
lipo "$FUWA_OUTPUT_DIR/Fuwa.app/Contents/MacOS/Fuwa" -verify_arch arm64 x86_64
(cd "$FUWA_OUTPUT_DIR" && shasum -a 256 -c "Fuwa-<public-version>.dmg.sha256")
```

Replace the placeholders with the actual version. Confirm the full designated
requirement matches the previous stable package. Stop if identity changes.
The current package has no Apple Developer ID signature or notarization. State
both limitations in the release notes. Do not substitute an ad-hoc-signed hosted build.
Use a separate output directory for each release so packaging preserves any
running development bundle. Packaging refuses to replace an app whose executable
is in use. Without `FUWA_OUTPUT_DIR`, the existing local-install output remains
`dist/Fuwa.app`. The installer `scripts/install-app.sh` uses that default.

Packaging creates a compressed DMG with the application and an Applications
shortcut. It checks the image, mounts it read-only, verifies the installer layout
and bundle code seal, and writes the SHA-256 file. Sparkle supports DMG update
archives, so the same reviewed image is signed for manual and in-app updates.
See [Sparkle distribution formats](https://sparkle-project.org/documentation/).

The stable local certificate has no Apple Team ID. For that signing profile
only, packaging gives the host `com.apple.security.cs.disable-library-validation`
so it can load the bundled, locally signed Sparkle framework. Other Hardened
Runtime protections remain enabled. Apple team-signed builds receive no such
exception. This does not change system Gatekeeper settings or update signature
verification. See [Apple's library validation rules](https://developer.apple.com/documentation/bundleresources/entitlements/com.apple.security.cs.disable-library-validation).

Packaging also runs `scripts/verify-framework-loading.sh` to load the embedded
framework using the host's signing identity and entitlements. A valid code seal
alone does not prove that dyld will allow the app to start. The probe covers the
trusted Mac's native architecture. Test launch, capture and update installation
separately and document Intel hardware coverage.

Promotion independently repeats the bundle, universal-binary, code-seal,
leaf-certificate, and designated-requirement checks on a hosted Mac. Stable
pins live in `scripts/release-signing-pins.json`, extracted from the public
`v0.1.1` archive whose hash is recorded there. The requirement pin describes
the embedded Requirement blob in each Mach-O slice.
Changing pins is a separate, explicit signing-identity migration.

## 3. Assemble the draft

Use `Fuwa v<public-version>` as the draft title. Extract the release body from
the tagged changelog with the same heading conversion used by the
[promotion workflow](../.github/workflows/promote-release.yml). Set `version`
to the public version without its leading `v`.

```sh
git show "v${version}:CHANGELOG.md" | awk -v heading="## [${version}]" '
  $0 == heading || index($0, heading " - ") == 1 {capture=1; next}
  capture && /^## / {exit}
  capture && /^### (English|中文)$/ {sub(/^### /, "## "); print; next}
  capture {print}
'
```

Review the output. Use that text for the draft so its `## English` and
`## 中文` sections match the updater. Upload exactly these two files to the
draft for the existing tag.

- `Fuwa-<public-version>.dmg`
- `Fuwa-<public-version>.dmg.sha256`

Verify the archive independently and record its SHA-256. Release notes must
state the signing/notarization status and distinguish automated checks from
native interactive acceptance. Do not add historical Windows packages or feeds
to a new Mac-only draft. Existing versioned Windows Releases remain archived
and unsupported. Current releases omit Windows feeds.

## 4. Promote the exact reviewed bytes

Run **Promote release draft** with the tag, accepted macOS archive SHA-256,
and the following confirmation, substituting the tag.

```text
publish Fuwa v<public-version> with unnotarized macOS assets
```

The following checks gate publication.

- The tag commit is on `origin/main`, its version matches `Info.plist`, and
  its tag CI succeeded.
- The stable draft initially contains exactly the two files above, and the
  accepted hash matches the archive and checksum.
- The read-only DMG contains `Fuwa.app` and an `/Applications` shortcut,
  matches the version and bundle ID,
  includes arm64/x86_64, passes deep/strict code sealing, and matches the
  pinned certificate and designated requirement in both Mach-O slices.
- Ed25519 signing uses the existing `FUWA_UPDATER_ED25519_PRIVATE_KEY`, verifies
  valid and altered payloads, and generates the same macOS `appcast.xml` path.
- The final inventory must contain exactly seven files. These are the DMG, its
  `.sha256` and `.sig`, `appcast.xml`, `appcast.xml.sig`, `latest.json` and
  `latest.json.sig`.
  The manifest contains exactly one `macos-universal` record.
- Preparation and final promotion both verify the DMG, detached feed/manifest
  signatures, and the appcast's embedded signed prefix against `SUPublicEDKey`.
  Forged signatures and same-length content changes stop publication.
- Assets must remain unchanged between the final verification snapshot and
  publication. The workflow rechecks the published state, inventory and `/latest`.

Keep required reviewers on the `release-promotion` GitHub environment. The
workflow signs and uploads metadata, then performs the protected final
publication step. It does not build packages, create tags, or repair drafts.
Review a partially processed draft before retrying. Restore the reviewed
two-file draft and keep the inventory checks enabled.

The updater private key stays in its GitHub Actions secret. Its recovery copy
is the maintainer's macOS login Keychain item for account
`app.yuxino.fuwa.updater`. Never commit, log or attach it to a Release.

## 5. Check the public download and upgrade

Follow the website download and the GitHub latest-release link. Check the
resolved tag, DMG filename, public SHA-256 and signatures against the reviewed
release. Verify the public feed and manifest identify the same package.
Compare the published English and Chinese notes with the updater notes.

On a Mac with the previous signed version installed, use **Settings → Check
for Updates**. Confirm the download, verify the restart completes and check
the installed version, signing requirement, saved preferences and capture.
Report what you exercised separately from the automated promotion checks.

For a local rollback, quit Fuwa and reinstall the previous verified app from
its versioned DMG. Recheck the installed version and signing identity. A local
rollback leaves GitHub and the public feed unchanged. Preserve published
versions, tags and assets. Ship any corrective changes with a new version
and a higher build number.
