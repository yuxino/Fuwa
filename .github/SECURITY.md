# Security Policy

## Supported versions

Security fixes are provided for the [latest released minor version of Fuwa](https://github.com/yuxino/fuwa/releases/latest) on macOS. Older release lines remain available for rollback. The discontinued Windows builds are unsupported, including archived 0.1.x packages.

## Reporting a vulnerability

Please use GitHub's private vulnerability reporting option on the [Fuwa Security page](https://github.com/yuxino/fuwa/security) when available. Include the following details.

- the affected Fuwa version, macOS version and Mac architecture
- clear reproduction steps
- the security impact and any relevant redacted logs or proof of concept
- whether the issue exposes window content, weakens a privacy-boundary cleanup, or requests unexpected macOS permissions

Do not include private screenshots, captured window contents, credentials, or personal data unless a maintainer has provided a secure channel. Do not open a public issue with vulnerability details. If private reporting is unavailable, open a minimal public issue asking for a private contact method without describing the vulnerability.

You can expect an acknowledgement within 7 days. The maintainers will validate the report, coordinate a fix and disclosure timeline, and credit reporters who want attribution.

## Scope

Particularly relevant reports include unintended retention or disclosure of window pixels, incorrect handling of lock/sleep/user-switch boundaries, input injection, use of private APIs, updater signature or fixed-feed bypasses, or supply-chain issues in release artifacts.

Fuwa uses Sparkle to verify the signed feed and update package against the Ed25519 public key in the installed app. Verification failure stops the update. Each current [release](../docs/releasing.md) includes a universal macOS DMG, its SHA-256 checksum, the Sparkle feed, a `latest.json` manifest and detached signatures for the DMG, feed and manifest. The app uses a local signing identity and has no Apple Developer ID signature or notarization.

Expected macOS permission prompts, inability to mirror DRM or secure system windows, and limitations already documented in the README are generally not vulnerabilities unless they can be used to bypass a security boundary.
