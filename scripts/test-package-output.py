#!/usr/bin/env python3
"""Exercise packaging preflight without a build or access to signing keys."""

import os
import plistlib
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path


class StagedPackageTests(unittest.TestCase):
    """Exercise the real output paths using only temporary files and local fixtures."""

    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="fuwa staging ")
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name).resolve()
        self.scripts = self.root / "scripts"
        self.scripts.mkdir()
        self.output = self.root / "output dir"
        self.app = self.output / "Fuwa.app"
        self.dmg = self.output / "Fuwa-1.5.3.dmg"
        self.checksum = self.dmg.with_suffix(".dmg.sha256")
        self.old = [self.app / "marker", self.dmg, self.checksum]
        self.app.mkdir(parents=True)
        executable = self.app / "Contents/MacOS/Fuwa"
        executable.parent.mkdir(parents=True)
        executable.write_text("fixture")
        executable.chmod(0o755)
        for item in self.old:
            item.write_text("old " + item.name)
        self.original = self.snapshot()
        self.source = self.root / ".build/artifacts/sparkle/Sparkle/Sparkle.xcframework"
        self.source /= "macos-arm64_x86_64/Sparkle.framework"
        (self.source / "Versions/B").mkdir(parents=True)
        (self.source / "Versions/B/Sparkle").write_text("fixture")
        (self.root / "Fuwa").write_text("fixture binary")
        (self.root / "Resources").mkdir()
        (self.root / "Resources/Info.plist").write_bytes(
            plistlib.dumps({"CFBundleShortVersionString": "1.5.3"}))
        self.stub("swift", 'print -r -- "$PWD"')
        self.stub("codesign-identity.sh", "print fixture")
        self.stub("interrupted-copy", 'mkdir "$2"\nprint partial > "$2/incomplete"\nexit 74')
        self.script = Path(__file__).with_name("package-app.sh").read_text()
        self.script = self.script.replace("/usr/bin/ditto", "interrupted-copy")

    def stub(self, name, body):
        script = self.scripts / name
        script.write_text("#!/bin/zsh -f\nset -eu\n" + body + "\n")
        script.chmod(0o755)

    def snapshot(self):
        return [(p.stat().st_ino, p.stat().st_mtime_ns, p.read_bytes()) for p in self.old]

    def package(self, universal="0", **extra):
        path = self.scripts / "package-app.sh"
        path.write_text(self.script)
        env = dict(PATH=f"{self.scripts}:/usr/bin:/bin", HOME=str(self.root),
                   TMPDIR=str(self.root), FUWA_BUILD_UNIVERSAL=universal,
                   FUWA_OUTPUT_DIR=str(self.output), **extra)
        return subprocess.run(["/bin/zsh", "-f", str(path)], env=env, cwd=self.root,
                              capture_output=True, text=True, timeout=10)

    def test_partial_copy_preserves_previous_release(self):
        result = self.package()
        self.assertEqual(result.returncode, 74, result.stderr)
        self.assertNotIn("Built ", result.stdout)
        self.assertTrue(all(p.is_file() for p in self.old))
        self.assertEqual(self.original, self.snapshot())
        self.assertEqual(set(self.output.iterdir()), {self.app, self.dmg, self.checksum})

    def test_archive_directories_and_dangling_links_are_not_replaceable(self):
        for path in (self.dmg, self.checksum):
            with self.subTest(path=path.name):
                path.unlink()
                path.mkdir()
                marker = path / "keep"
                marker.write_text("unrelated")
                result = self.package()
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertIn(f"unexpected package output: {path}", result.stderr)
                self.assertEqual(marker.read_text(), "unrelated")
                marker.unlink()
                path.rmdir()
                path.symlink_to(self.root / "missing")
                result = self.package()
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertIn(f"unexpected package output: {path}", result.stderr)
                self.assertTrue(path.is_symlink())
                path.unlink()
                path.write_text("old " + path.name)


class PackageOutputTests(unittest.TestCase):
    def setUp(self):
        temporary = tempfile.TemporaryDirectory(prefix="fuwa-package-output-")
        self.addCleanup(temporary.cleanup)
        self.root = Path(temporary.name)
        scripts = self.root / "scripts"
        scripts.mkdir()
        self.package = scripts / "package-app.sh"
        shutil.copy2(Path(__file__).with_name("package-app.sh"), self.package)
        identity = scripts / "codesign-identity.sh"
        identity.write_text("#!/bin/zsh\nprint -u2 -- 'signing preflight reached'\nexit 93\n")
        identity.chmod(0o755)
        self.default_output = self.root / "dist"
        self.binary = self.default_output / "Fuwa.app/Contents/MacOS/Fuwa"
        self.binary.parent.mkdir(parents=True)
        subprocess.run(["/usr/bin/cc", "-x", "c", "-o", str(self.binary), "-"],
                       input="#include <unistd.h>\nint main(void) { sleep(60); return 0; }\n",
                       text=True, check=True, capture_output=True)
        self.original_binary = self.binary.read_bytes()
        self.process = subprocess.Popen([str(self.binary)])
        self.addCleanup(self.stop_process)

    def stop_process(self):
        if self.process.poll() is None:
            self.process.terminate()
        self.process.wait(timeout=5)

    def run_package(self, output=None):
        environment = dict(os.environ)
        environment.pop("FUWA_OUTPUT_DIR", None)
        environment["FUWA_BUILD_UNIVERSAL"] = "1"
        if output is not None:
            environment["FUWA_OUTPUT_DIR"] = str(output)
        return subprocess.run(["zsh", str(self.package)], env=environment,
                              capture_output=True, text=True, timeout=10)

    def test_unrelated_sparkle_cannot_satisfy_a_missing_target(self):
        scripts = self.package.parent
        (scripts / "codesign-identity.sh").write_text("#!/bin/zsh\nprint fixture\n")
        swift = scripts / "swift"
        swift.write_text('#!/bin/zsh\nprint -r -- "$PWD"\n')
        swift.chmod(0o755)
        orphan = self.root / ".build/artifacts/old/Sparkle/Sparkle.xcframework"
        (orphan / "macos-arm64_x86_64/Sparkle.framework").mkdir(parents=True)

        for mode in ("0", "1"):
            with self.subTest(universal=mode):
                env = dict(os.environ, FUWA_BUILD_UNIVERSAL=mode,
                           FUWA_OUTPUT_DIR=str(self.root / "isolated"),
                           PATH=f"{scripts}:/usr/bin:/bin")
                result = subprocess.run(["zsh", str(self.package)], env=env,
                                        capture_output=True, text=True, timeout=10)
                self.assertEqual(result.returncode, 1, result.stderr)
                self.assertIn("Sparkle.framework was not resolved", result.stderr)

    def test_running_default_bundle_is_preserved_before_signing(self):
        result = self.run_package()
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("package output is in use", result.stderr)
        self.assertNotIn("signing preflight reached", result.stderr)
        self.assertEqual(self.binary.read_bytes(), self.original_binary)
        self.assertIsNone(self.process.poll())

    def test_isolated_release_output_can_proceed_while_default_is_running(self):
        result = self.run_package(self.root / "dist/release-9.8.7")
        self.assertEqual(result.returncode, 93, result.stderr)
        self.assertIn("signing preflight reached", result.stderr)
        self.assertEqual(self.binary.read_bytes(), self.original_binary)
        self.assertIsNone(self.process.poll())

    def test_running_explicit_output_is_also_preserved(self):
        result = self.run_package(self.default_output)
        self.assertEqual(result.returncode, 1, result.stderr)
        self.assertIn("package output is in use", result.stderr)
        self.assertNotIn("signing preflight reached", result.stderr)


if __name__ == "__main__":
    unittest.main()
