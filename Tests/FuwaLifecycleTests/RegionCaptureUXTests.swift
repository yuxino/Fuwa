import AppKit
import CoreMedia
import Foundation
import FuwaCore
import SwiftUI
import Testing
@testable import Fuwa

@Suite(.serialized)
@MainActor
struct RegionCaptureUXTests {
    @Test func regionConfigurationUsesDisplayLocalSourceRectAndRetinaPixels() {
        let rect = CGRect(x: 100, y: 584, width: 320, height: 240)
        let native = PinSession.makeConfiguration(
            pointSize: rect.size, pointScale: 2, frameRate: .fifteen, displaySourceRect: rect)
        #expect(native.sourceRect == rect)
        #expect(native.width == 640 && native.height == 480)
        #expect(native.minimumFrameInterval == CMTime(value: 1, timescale: 15))
        let reduced = PinSession.makeConfiguration(
            pointSize: rect.size, pointScale: 2,
            captureQuality: CaptureQuality(percentage: 50)!, displaySourceRect: rect)
        #expect(reduced.sourceRect == rect)
        #expect(reduced.width == 320 && reduced.height == 240)
        let overridden = PinSession.makeConfiguration(
            pointSize: CGSize(width: 1200, height: 800), pointScale: 1,
            captureRegion: NormalizedCaptureRegion(x: 0.25, y: 0.1, width: 0.5, height: 0.3),
            displaySourceRect: rect)
        #expect(overridden.sourceRect == rect)
        let nonRetina = PinSession.makeConfiguration(pointSize: rect.size, pointScale: 1, displaySourceRect: rect)
        #expect(nonRetina.width == 320 && nonRetina.height == 240)
    }

    @Test func regionShortcutPersistsIndependentlyAndFallsBackOnCorruption() throws {
        let suite = "FuwaRegionCaptureUX.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: suite))
        defer { defaults.removePersistentDomain(forName: suite) }
        let store = AppSettingsStore(defaults: defaults)
        #expect(store.regionCaptureShortcut == .defaultRegionCapture)
        let shortcut = KeyboardShortcut(keyCode: 4, keyLabel: "H", modifiers: [.control, .option])
        store.regionCaptureShortcut = shortcut
        let restored = AppSettingsStore(defaults: defaults)
        #expect(restored.regionCaptureShortcut == shortcut)
        #expect(restored.shortcut == .defaultPin)
        #expect(restored.visibilityShortcut == .defaultVisibility)
        let invalid = KeyboardShortcut(keyCode: 4, keyLabel: "H", modifiers: [.shift])
        store.regionCaptureShortcut = invalid
        #expect(restored.regionCaptureShortcut == shortcut)
        defaults.set(Data("invalid".utf8), forKey: "regionCaptureShortcut")
        #expect(restored.regionCaptureShortcut == .defaultRegionCapture)
    }

    @Test func regionShortcutConflictRollsBackAndKeepsInactiveState() async {
        var actions = FuwaAppActions()
        actions.updateRegionCaptureShortcut = { _ in .conflict }
        let model = AppModel(regionCaptureShortcutIsActive: false, actions: actions)
        model.updateRegionCaptureShortcut(.defaultPin)
        await settle { !model.isUpdatingRegionShortcut }
        #expect(model.regionCaptureShortcut == .defaultRegionCapture)
        #expect(!model.regionCaptureShortcutIsActive)
        #expect(model.notice?.kind == .error)
    }

    @Test func regionShortcutRegistrationCommitsAndActivates() async {
        var actions = FuwaAppActions()
        actions.updateRegionCaptureShortcut = { _ in .registered }
        let model = AppModel(regionCaptureShortcutIsActive: false, actions: actions)
        let proposed = KeyboardShortcut(keyCode: 4, keyLabel: "H", modifiers: [.control, .option])
        model.updateRegionCaptureShortcut(proposed)
        await settle { !model.isUpdatingRegionShortcut }
        #expect(model.regionCaptureShortcut == proposed)
        #expect(model.regionCaptureShortcutIsActive)
        #expect(model.notice == nil)
    }

    @Test func regionShortcutUpdateWaitsForRecordingToEnd() async {
        var actions = FuwaAppActions()
        actions.updateRegionCaptureShortcut = { _ in .registered }
        let model = AppModel(actions: actions)
        var recordingStates: [Bool] = []
        model.onShortcutRecordingChanged = { recordingStates.append($0) }
        model.setShortcutRecording(true, for: .pin)
        let proposed = KeyboardShortcut(keyCode: 4, keyLabel: "H", modifiers: [.control, .option])
        model.updateRegionCaptureShortcut(proposed)
        #expect(model.regionCaptureShortcut == .defaultRegionCapture)
        #expect(!model.isUpdatingRegionShortcut)
        model.setShortcutRecording(false, for: .pin)
        await settle { !model.isUpdatingRegionShortcut && model.regionCaptureShortcut == proposed }
        #expect(model.regionCaptureShortcut == proposed)
        #expect(recordingStates == [true, false])
    }

    @Test func beginRegionCaptureIsSingleFlightWhileTheOverlayIsUp() {
        var calls = 0
        var actions = FuwaAppActions()
        actions.beginRegionCapture = { calls += 1 }
        let model = AppModel(actions: actions)
        model.beginRegionCapture()
        #expect(calls == 1)
        model.setRegionCaptureOverlayActive(true)
        #expect(model.isCapturingRegion)
        model.beginRegionCapture()
        #expect(calls == 1)
        model.setRegionCaptureOverlayActive(false)
        model.beginRegionCapture()
        #expect(calls == 2)
    }

    @Test func registrationStatesCoverAllThreeShortcuts() {
        let model = AppModel()
        model.updateShortcutRegistrationStates(pin: false, visibility: true, region: false)
        #expect(!model.shortcutIsActive)
        #expect(model.visibilityShortcutIsActive)
        #expect(!model.regionCaptureShortcutIsActive)
    }

    @Test func regionPinsNeverOfferWindowOnlyActions() {
        var options = PinOptions()
        options.presentationMode = .reference
        let region = PinSnapshot(id: UUID(), sourceWindowID: 0, applicationName: "Region",
                                 bundleIdentifier: nil, windowTitle: "Display 1",
                                 state: .live, errorMessage: nil, options: options, isRegionPin: true)
        #expect(!region.canChooseArea)
        let window = PinSnapshot(id: UUID(), sourceWindowID: 42, applicationName: "Editor",
                                 bundleIdentifier: nil, windowTitle: "Document",
                                 state: .live, errorMessage: nil, options: options)
        #expect(window.canChooseArea)
    }

    @Test func regionCopyIsCompleteAndFormatsTheDisplayNumber() {
        let keys: [FuwaString] = [.selectRegion, .regionShortcut, .regionShortcutNote, .regionOverlayInstructions,
                                  .regionPin, .regionDisplayTitle, .cornerRadius, .cornerRadiusHelp,
                                  .alwaysOnTop, .alwaysOnTopHelp,
                                  .errorRegionDisplayUnavailable, .errorRegionSelectionInvalid]
        for language in FuwaLanguage.allCases {
            let copy = FuwaCopy(language: language)
            for key in keys {
                #expect(copy.hasTranslation(for: key))
                #expect(!copy.text(key).isEmpty && copy.text(key) != key.rawValue)
            }
            let title = copy.formatted(.regionDisplayTitle, values: ["number": "2"])
            #expect(title.contains("2"))
            #expect(!title.contains("{number}"))
        }
    }

    @Test func hoverToolbarDegradesToFitSmallPinsInEveryLanguage() {
        _ = NSApplication.shared
        var options = PinOptions()
        options.presentationMode = .reference
        let pin = PinSnapshot(id: UUID(), sourceWindowID: 0, applicationName: "Region",
                              bundleIdentifier: nil, windowTitle: "Display 1",
                              state: .live, errorMessage: nil, options: options, isRegionPin: true)
        for language in FuwaLanguage.allCases {
            let model = AppModel(copy: FuwaCopy(language: language))
            model.updatePins([pin])
            for width in [CGFloat(252), 160, 84] {
                let host = NSHostingView(rootView: PinHoverToolbarView(model: model, pinID: pin.id)
                    .frame(width: width))
                #expect(host.fittingSize.width <= width + 1)
                #expect(host.fittingSize.height <= 35)
            }
        }
    }

    private func settle(until condition: () -> Bool) async {
        let deadline = ContinuousClock.now.advanced(by: .seconds(2))
        while !condition(), ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
        #expect(condition())
    }
}