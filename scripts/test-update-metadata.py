#!/usr/bin/env python3

from __future__ import annotations

import base64
import json
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path


def run(
    *arguments: str,
    succeeds: bool = True,
    error_contains: str | None = None,
) -> subprocess.CompletedProcess[str]:
    result = subprocess.run(arguments, capture_output=True, text=True, check=False)
    if (result.returncode == 0) != succeeds:
        raise RuntimeError(
            f"unexpected exit {result.returncode}: {' '.join(arguments)}\n{result.stderr}"
        )
    if error_contains is not None and error_contains not in result.stderr:
        raise RuntimeError(
            f"missing error {error_contains!r}: {' '.join(arguments)}\n{result.stderr}"
        )
    return result


with tempfile.TemporaryDirectory(prefix="fuwa-update-metadata-tests-") as root_value:
    root = Path(root_value)
    assets = root / "assets"
    metadata = root / "metadata"
    assets.mkdir()
    notes = root / "notes.txt"
    reviewed = "## English\n\n- Signed updater fixture notes.\n\n## 中文\n\n- 更新说明 & 安装要求。"
    notes.write_text(reviewed, encoding="utf-8")
    version = "9.8.7"
    names = (f"Fuwa-{version}.dmg",)
    for index, name in enumerate(names):
        (assets / name).write_bytes(f"fixture-{index}".encode("ascii"))

    # This fixed, publicly visible key is only for generated test fixtures.
    private_seed = bytes(range(32))
    private_key = base64.b64encode(private_seed).decode("ascii")
    swift_signer = root / "sign.swift"
    swift_signer.write_text(f"""
import CryptoKit
import Foundation
let seed = Data(base64Encoded: "{private_key}")!
let key = try Curve25519.Signing.PrivateKey(rawRepresentation: seed)
if CommandLine.arguments[1] == "--public-key" {{
    print(key.publicKey.rawRepresentation.base64EncodedString())
}} else {{
    let payload = try Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))
    let signature = try key.signature(for: payload)
    print(signature.base64EncodedString())
}}
""", encoding="utf-8")
    openssl_private_key = root / "private-key.der"
    openssl_private_key.write_bytes(
        bytes.fromhex("302e020100300506032b657004220420") + private_seed
    )

    def sign(path: Path) -> str:
        if sys.platform == "darwin":
            result = run("swift", str(swift_signer), str(path))
            return result.stdout.strip()
        result = subprocess.run(
            [
                "openssl", "pkeyutl", "-sign", "-rawin",
                "-inkey", str(openssl_private_key), "-keyform", "DER",
                "-in", str(path),
            ],
            capture_output=True,
            check=False,
        )
        if result.returncode != 0:
            raise RuntimeError(result.stderr.decode("utf-8", errors="replace"))
        return base64.b64encode(result.stdout).decode("ascii")

    if sys.platform == "darwin":
        public_key = run("swift", str(swift_signer), "--public-key").stdout.strip()
    else:
        public = subprocess.run(
            [
                "openssl", "pkey", "-inform", "DER",
                "-in", str(openssl_private_key), "-pubout", "-outform", "DER",
            ],
            capture_output=True,
            check=False,
        )
        if public.returncode != 0:
            raise RuntimeError(public.stderr.decode("utf-8", errors="replace"))
        if not public.stdout.startswith(bytes.fromhex("302a300506032b6570032100")):
            raise RuntimeError("OpenSSL returned an unexpected Ed25519 public key")
        public_key = base64.b64encode(public.stdout[-32:]).decode("ascii")

    for name in names:
        asset = assets / name
        asset.with_name(asset.name + ".sig").write_text(sign(asset) + "\n", encoding="ascii")

    tool = str(Path(__file__).with_name("update-metadata.py"))
    generate = (
        "python3", tool, "generate",
        "--version", version,
        "--build", "42",
        "--published-at", "Wed, 02 Sep 2026 00:00:00 +0000",
        "--release-notes", str(notes),
        "--asset-dir", str(assets),
        "--output-dir", str(metadata),
    )
    run(*generate)
    feed = metadata / "appcast.xml"
    assert ET.parse(feed).findtext("./channel/item/description") == reviewed
    original = feed.read_bytes()
    for invalid in (
        "## English\n\n- English only",
        "## 中文\n\n- 只有中文",
        "## 中文\n中文\n## English\nEnglish",
        "## English\n \n## 中文\n中文",
        "## English\nEnglish\n## 中文\n \n",
        reviewed + "\n## 中文\n重复",
    ):
        notes.write_text(invalid, encoding="utf-8")
        run(*generate, succeeds=False, error_contains="## English")
        assert feed.read_bytes() == original
    notes.write_text(reviewed, encoding="utf-8")
    run(
        "python3", tool, "verify",
        "--asset-dir", str(assets),
        "--metadata-dir", str(metadata),
    )
    run(
        "python3", tool, "verify",
        "--asset-dir", str(assets),
        "--metadata-dir", str(metadata),
        "--require-signed-feeds",
        succeeds=False,
    )
    run(
        "python3", tool, "verify",
        "--asset-dir", str(assets),
        "--metadata-dir", str(metadata),
        "--require-signed-feeds",
        "--ed25519-public-key", public_key,
        succeeds=False,
        error_contains="latest.json.sig",
    )

    latest_path = metadata / "latest.json"
    signed_prefix = feed.read_bytes() + b"\n"
    embedded_signature_file = root / "unsigned-appcast.xml"
    embedded_signature_file.write_bytes(signed_prefix)
    embedded_signature = sign(embedded_signature_file)
    feed.write_bytes(
        signed_prefix
        + (
            f"<!-- sparkle-signatures: edSignature: {embedded_signature} "
            f"length: {len(signed_prefix)} -->\n"
        ).encode("ascii")
    )
    feed.with_name(feed.name + ".sig").write_text(sign(feed) + "\n", encoding="ascii")
    latest_path.with_name(latest_path.name + ".sig").write_text(
        sign(latest_path) + "\n", encoding="ascii"
    )

    def verify_signed(*, succeeds: bool = True, error_contains: str | None = None) -> None:
        run(
            "python3", tool, "verify",
            "--asset-dir", str(assets),
            "--metadata-dir", str(metadata),
            "--require-signed-feeds",
            "--ed25519-public-key", public_key,
            succeeds=succeeds,
            error_contains=error_contains,
        )

    verify_signed()

    run(
        "python3", tool, "generate",
        "--version", version,
        "--build", "42",
        "--published-at", "tag v9.8.7\nWed, 02 Sep 2026 00:00:00 +0000",
        "--release-notes", str(notes),
        "--asset-dir", str(assets),
        "--output-dir", str(metadata),
        succeeds=False,
    )

    original_latest = latest_path.read_text(encoding="utf-8")
    latest = json.loads(original_latest)
    assert set(latest["assets"]) == {"macos-universal"}
    assert {path.name for path in metadata.iterdir()} == {
        "appcast.xml", "appcast.xml.sig", "latest.json", "latest.json.sig"
    }
    assert latest["assets"]["macos-universal"]["name"] == f"Fuwa-{version}.dmg"
    assert latest["assets"]["macos-universal"]["url"].endswith(f"/Fuwa-{version}.dmg")
    latest["assets"]["macos-universal"]["name"] = f"Fuwa-{version}.zip"
    latest_path.write_text(json.dumps(latest), encoding="utf-8")
    run("python3", tool, "verify", "--asset-dir", str(assets), "--metadata-dir", str(metadata), succeeds=False)
    latest = json.loads(original_latest)
    # A retired-platform record must not silently re-enter the release contract.
    latest["assets"]["windows-x64"] = dict(latest["assets"]["macos-universal"])
    latest_path.write_text(json.dumps(latest), encoding="utf-8")
    run(
        "python3", tool, "verify",
        "--asset-dir", str(assets),
        "--metadata-dir", str(metadata),
        succeeds=False,
    )
    latest = json.loads(original_latest)
    latest["assets"]["macos-universal"]["sha256"] = "0" * 64
    latest_path.write_text(json.dumps(latest), encoding="utf-8")
    run(
        "python3", tool, "verify",
        "--asset-dir", str(assets),
        "--metadata-dir", str(metadata),
        succeeds=False,
    )
    latest_path.write_text(original_latest, encoding="utf-8")

    original_feed = feed.read_bytes()
    feed.write_text("<rss><broken>", encoding="utf-8")
    run(
        "python3", tool, "verify",
        "--asset-dir", str(assets),
        "--metadata-dir", str(metadata),
        succeeds=False,
    )
    feed.write_bytes(original_feed)

    signature_path = assets / f"{names[0]}.sig"
    original_asset_signature = signature_path.read_text(encoding="ascii")
    signature_path.write_text("not-base64\n", encoding="ascii")
    run(
        "python3", tool, "verify",
        "--asset-dir", str(assets),
        "--metadata-dir", str(metadata),
        succeeds=False,
    )
    signature_path.write_text(original_asset_signature, encoding="ascii")

    random_signature = base64.b64encode(bytes(reversed(range(64)))).decode("ascii")
    signature_path.write_text(random_signature + "\n", encoding="ascii")
    latest = json.loads(original_latest)
    latest["assets"]["macos-universal"]["edSignature"] = random_signature
    latest_path.write_text(json.dumps(latest), encoding="utf-8")
    verify_signed(succeeds=False, error_contains=names[0])
    latest_path.write_text(original_latest, encoding="utf-8")
    signature_path.write_text(original_asset_signature, encoding="ascii")
    restored_record = json.loads(latest_path.read_text(encoding="utf-8"))["assets"]["macos-universal"]
    assert signature_path.read_text(encoding="ascii").strip() == restored_record["edSignature"], (
        signature_path.read_text(encoding="ascii"), restored_record["edSignature"]
    )

    original_feed_signature = feed.with_name(feed.name + ".sig").read_text(encoding="ascii")
    feed.with_name(feed.name + ".sig").write_text(random_signature + "\n", encoding="ascii")
    verify_signed(succeeds=False, error_contains="for appcast.xml")
    feed.with_name(feed.name + ".sig").write_text(original_feed_signature, encoding="ascii")

    original_latest_signature = latest_path.with_name(latest_path.name + ".sig").read_text(encoding="ascii")
    latest_path.with_name(latest_path.name + ".sig").write_text(
        random_signature + "\n", encoding="ascii"
    )
    verify_signed(succeeds=False, error_contains="for latest.json")
    latest_path.with_name(latest_path.name + ".sig").write_text(
        original_latest_signature, encoding="ascii"
    )

    forged_feed = original_feed.replace(
        embedded_signature.encode("ascii"), random_signature.encode("ascii"), 1
    )
    assert forged_feed != original_feed
    feed.write_bytes(forged_feed)
    # Re-sign the complete forged feed so only its embedded signature is invalid.
    feed.with_name(feed.name + ".sig").write_text(sign(feed) + "\n", encoding="ascii")
    verify_signed(succeeds=False, error_contains="Sparkle feed comment")
    feed.write_bytes(original_feed)
    feed.with_name(feed.name + ".sig").write_text(original_feed_signature, encoding="ascii")

    altered_feed = original_feed.replace(
        b"Signed updater fixture notes.", b"signed updater fixture notes.", 1
    )
    assert len(altered_feed) == len(original_feed)
    assert altered_feed != original_feed
    feed.write_bytes(altered_feed)
    verify_signed(succeeds=False, error_contains="for appcast.xml")
    feed.write_bytes(original_feed)
    verify_signed()

print("Fuwa update metadata fixture tests passed")
