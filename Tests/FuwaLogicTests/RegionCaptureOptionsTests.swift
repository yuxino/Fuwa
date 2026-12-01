import Foundation
import FuwaCore

func runRegionCaptureOptionsTests(runner: inout LogicTestRunner) {
    let regionShortcut = KeyboardShortcut.defaultRegionCapture
    runner.expect(regionShortcut.keyCode == 15, "the region shortcut uses the R physical key")
    runner.expect(regionShortcut.keyLabel == "R", "the region shortcut has a readable R label")
    runner.expect(regionShortcut.modifiers == [.shift, .command], "the region shortcut defaults to Shift-Command-R")
    runner.expect(regionShortcut.displayString == "⇧⌘R", "the region shortcut renders as ⇧⌘R")
    runner.expect(regionShortcut.validationError == nil, "the default region shortcut is valid")
    runner.expect(
        !regionShortcut.hasSameKeyCombination(as: .defaultPin)
            && !regionShortcut.hasSameKeyCombination(as: .defaultVisibility),
        "the three default shortcuts never collide with each other"
    )
    do {
        let data = try JSONEncoder().encode(regionShortcut)
        let decoded = try JSONDecoder().decode(KeyboardShortcut.self, from: data)
        runner.expect(decoded == regionShortcut, "the region shortcut survives a Codable round trip")
        let update = try KeyboardShortcutUpdate(previous: regionShortcut, proposed: .defaultPin)
        runner.expect(update.rolledBackValue == regionShortcut,
                      "a conflicting region shortcut rolls back to the exact previous value")
    } catch {
        runner.expect(false, "region shortcut persistence should be constructible: \(error)")
    }

    let defaults = PinOptions()
    runner.expect(defaults.cornerRadius == 12, "new pins default to a 12-point corner radius")
    runner.expect(defaults.alwaysOnTop, "new pins default to always-on-top")
    var reference = PinOptions()
    reference.presentationMode = .reference
    runner.expect(reference.referenceCornerRadius == 12, "reference pictures apply the stored radius")
    runner.expect(defaults.referenceCornerRadius == 0, "follow-mode overlays stay pixel-exact with square corners")

    for (input, expected) in [(-5.0, 0.0), (40.0, 24.0), (0.0, 0.0), (24.0, 24.0), (7.5, 7.5)] {
        runner.expect(PinOptions.sanitizedCornerRadius(input) == expected,
                      "corner radius \(input) sanitizes to \(expected)")
    }
    runner.expect(PinOptions.sanitizedCornerRadius(.nan) == 12, "a non-finite radius falls back to the default")
    runner.expect(PinOptions.sanitizedCornerRadius(.infinity) == 12, "an infinite radius falls back to the default")

    var mutated = PinOptions()
    mutated.cornerRadius = 999
    runner.expect(mutated.cornerRadius == 24, "assigning an out-of-range radius clamps immediately")
    mutated.cornerRadius = -1
    runner.expect(mutated.cornerRadius == 0, "assigning a negative radius clamps immediately")

    do {
        let legacy = try JSONDecoder().decode(PinOptions.self, from: Data("{}".utf8))
        runner.expect(legacy == PinOptions(), "legacy option payloads keep their existing meaning")
        let stored = try JSONDecoder().decode(
            PinOptions.self,
            from: Data(#"{"cornerRadius": 999, "alwaysOnTop": false}"#.utf8)
        )
        runner.expect(stored.cornerRadius == 24, "decoded corner radii are sanitized")
        runner.expect(!stored.alwaysOnTop, "a stored always-on-top choice survives decoding")
        let data = try JSONEncoder().encode(stored)
        let decoded = try JSONDecoder().decode(PinOptions.self, from: data)
        runner.expect(decoded == stored, "region-era options survive a Codable round trip")
    } catch {
        runner.expect(false, "option decoding should succeed: \(error)")
    }
}