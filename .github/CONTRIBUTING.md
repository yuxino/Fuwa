# Contributing to Fuwa

We welcome bug fixes, improvements, documentation and translations. Keep changes focused, process captured content on the Mac and support macOS 14 or later.

## AI-assisted contributions

AI-assisted contributions are welcome. You may use AI tools to help write code, documentation, translations, and tests. Review and understand every change you submit, run the relevant checks, and describe what changed and how you verified it in the pull request.

## Before you start

- Search existing issues and pull requests before opening a new one.
- For behavior changes or substantial features, open an issue first so the interaction, privacy impact, and scope can be agreed on.
- Never attach sensitive screenshots, window titles, captured pixels, or credentials to an issue or test fixture.

## Development setup

Fuwa is a Swift 6 package with Sparkle for signed application updates. Use a macOS toolchain that supports Swift tools version 6.2.

```sh
git clone https://github.com/yuxino/fuwa.git
cd fuwa
swift package dump-package
swift build --configuration release --product Fuwa -Xswiftc -Osize \
  -Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors
swift run --configuration release -Xswiftc -Osize \
  -Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors FuwaLogicTests
swift test -Xswiftc -strict-concurrency=complete -Xswiftc -warnings-as-errors
```

`FuwaLogicTests` exercises deterministic logic. `swift test` runs the lifecycle and interaction suites. Report any skipped live-capture tests separately. Follow the [CI workflow](workflows/ci.yml) for packaging, icon and update checks.

For manual testing on a development Mac, first quit Fuwa and preserve your installed copy. The installer targets `/Applications/Fuwa.app` and checks the existing signing requirement before replacement.

```sh
./scripts/setup-local-signing.sh  # once per Mac
./scripts/install-app.sh
```

Packaging requires a stable local identity. It does not provide an Apple Developer ID signature or notarization.

Never run permission-sensitive checks from `.build`, a changing temporary path, or an ad-hoc-signed app. A deliberate signing-identity migration must be reviewed separately and accepted as requiring one final macOS authorization.

## Design and privacy constraints

All contributions must follow these rules.

- Use public macOS APIs. Do not use private WindowServer APIs, process injection or SIP workarounds.
- Keep captured pixels local and out of logs, fixtures, disk caches, analytics, and network requests.
- Request Screen Recording only when the user explicitly chooses to grant access or initiates a pin. Fuwa does not request Accessibility permission.
- Request each macOS privacy permission at most once. After a denial, keep the user in the existing Settings guidance instead of reopening the system prompt.
- Preserve the bundle identifier, stable signing identity, and canonical install path across rebuilds and verify the full designated requirement before replacement.
- Clear retained pixels synchronously on lock, sleep, user switch, and quit, and clear them when Screen Recording revocation is detected.
- Treat Topit only as product research. Do not copy its AGPL-licensed source, assets, copy, tests, file structure, or implementation details into Fuwa. See [the independent implementation statement](../docs/independent-implementation.md).

## Pull requests

Keep each pull request focused. Include the following.

- a concise description of the user-visible behavior and motivation
- tests for deterministic logic changes
- manual verification notes for ScreenCaptureKit, permissions, or lifecycle behavior
- documentation updates when behavior or privacy handling changes
- results of the strict macOS build, logic tests and lifecycle tests

Avoid unrelated formatting or refactoring. For interface changes, check the seven supported languages, keyboard navigation and accessibility labels. When editing the README, preserve the installation headings linked from the website and update all six [translations](../docs/readme).

## Release boundary

Fuwa supports macOS only. Do not reintroduce Windows targets, dependencies, installers, feeds, or release requirements without an explicit product-scope decision. Historical Windows code and packages remain in Git history and existing Releases.

Tag CI runs the macOS build and tests. Publication is a separate action. A trusted Mac produces and verifies the stable-identity universal archive. Maintainers assemble a draft containing that archive and its checksum, then use protected manual promotion with the accepted archive hash. See [the release runbook](../docs/releasing.md).

By submitting a contribution, you agree that it may be distributed under the repository's [MIT License](../LICENSE), and you confirm that you have the right to contribute it.
