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
    private func overlay(_ displayID: CGDirectDisplayID, _ frame: CGRect) -> RegionCaptureOverlayView {
        let view = RegionCaptureOverlayView(frame: CGRect(origin: .zero, size: frame.size))
        view.screenFrame = frame
        view.displayID = displayID
        return view
    }

    private func key(_ code: UInt16, _ flags: NSEvent.ModifierFlags = [], text: String = "",
                     repeated: Bool = false) throws -> NSEvent {
        try #require(NSEvent.keyEvent(
            with: .keyDown, location: .zero, modifierFlags: flags, timestamp: 0,
            windowNumber: 0, context: nil, characters: text, charactersIgnoringModifiers: text,
            isARepeat: repeated, keyCode: code
        ))
    }

    private func mouse(_ type: NSEvent.EventType, x: CGFloat, y: CGFloat) throws -> NSEvent {
        try #require(NSEvent.mouseEvent(
            with: type, location: CGPoint(x: x, y: y), modifierFlags: [], timestamp: 0,
            windowNumber: 0, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
        ))
    }

    @Test func selectAllOnlyActsOnTheOverlayAndWaitsForReturn() throws {
        let controller = RegionCaptureOverlayController()
        let display = CGRect(x: -32768, y: -32768, width: 65536, height: 65536)
        let view = overlay(11, display)
        var captures: [RegionSelection] = []
        var cancelled = 0
        controller.begin(in: [view], onConfirm: { captures.append($0) }, onCancel: { cancelled += 1 })
        let selectAll = try key(0, .command, text: "a")
        for event in [
            try key(0, text: "a"),
            try key(0, [.command, .shift], text: "A"),
            try key(0, .command, text: "q"),
            try key(0, .command, text: "a", repeated: true)
        ] {
            view.keyDown(with: event)
            #expect(view.selection == nil)
        }
        #expect(view.performKeyEquivalent(with: selectAll))
        #expect(view.selection?.appKitRect == display)
        for code: UInt16 in [123, 124, 125, 126] { view.keyDown(with: try key(code)) }
        #expect(view.selection?.appKitRect == display)
        #expect(captures.isEmpty && cancelled == 0)
        view.keyDown(with: try key(36))
        #expect(captures.count == 1 && captures.first?.displayID == 11)
        #expect(captures.first?.appKitRect == display)
        #expect(cancelled == 0 && !controller.isActive && view.controller == nil)
        #expect(view.selection == nil)
        #expect(!view.performKeyEquivalent(with: selectAll))
        view.keyDown(with: try key(36))
        #expect(captures.count == 1)
    }

    @Test func pointerChoosesOneDisplayIncludingSharedEdges() throws {
        let controller = RegionCaptureOverlayController()
        let primary = overlay(1, CGRect(x: 0, y: 0, width: 1920, height: 1080))
        let left = overlay(2, CGRect(x: -1280, y: -24, width: 1280, height: 1024))
        let above = overlay(3, CGRect(x: 100, y: 1080, width: 1440, height: 900))
        let screens = [primary, left, above]
        var captures: [RegionSelection] = []
        controller.begin(in: screens, onConfirm: { captures.append($0) }, onCancel: {})
        controller.selectDisplay(at: CGPoint(x: -100, y: 1500))
        #expect(screens.allSatisfy { $0.selection == nil })
        for (point, view) in [
            (CGPoint(x: -1280, y: 1000), left),
            (CGPoint(x: 0, y: 1000), primary),
            (CGPoint(x: 120, y: 1081), above),
            (CGPoint(x: 120, y: 1080), primary),
            (CGPoint(x: -320, y: -12), left)
        ] {
            controller.selectDisplay(at: point)
            #expect(screens.compactMap { $0.selection?.displayID } == [view.displayID])
            let selected = try #require(view.selection)
            #expect(selected.appKitRect == view.screenFrame)
            #expect(RegionCaptureGeometry.sourceRect(
                selection: selected.appKitRect, displayAppKitBounds: selected.displayAppKitBounds
            ) == CGRect(origin: .zero, size: view.screenFrame.size))
            #expect(captures.isEmpty)
        }
        primary.keyDown(with: try key(76))
        #expect(captures.count == 1 && captures.first?.displayID == 2)
        #expect(screens.allSatisfy { $0.selection == nil && $0.controller == nil })
    }

    @Test func arrowsMoveAReleasedMarqueeInPointsAndKeepItsSizeAtTheEdges() throws {
        let controller = RegionCaptureOverlayController()
        let frame = CGRect(x: -900, y: -30, width: 900, height: 600)
        let view = overlay(9, frame)
        var capture: RegionSelection?
        controller.begin(in: [view], onConfirm: { capture = $0 }, onCancel: {})
        view.mouseDown(with: try mouse(.leftMouseDown, x: 899, y: 599))
        view.mouseDragged(with: try mouse(.leftMouseDragged, x: 1, y: 1))
        let original = CGRect(x: -899, y: -29, width: 898, height: 598)
        view.keyDown(with: try key(125))
        view.keyDown(with: try key(36))
        controller.selectDisplay(at: CGPoint(x: -20, y: 50))
        #expect(view.selection?.appKitRect == original && capture == nil)
        view.mouseUp(with: try mouse(.leftMouseUp, x: 1, y: 1))
        view.keyDown(with: try key(123, .command))
        #expect(view.selection?.appKitRect == original)
        for code: UInt16 in [123, 125, 123, 125] {
            view.keyDown(with: try key(code, [.function, .numericPad]))
        }
        #expect(view.selection?.appKitRect == original.offsetBy(dx: -1, dy: -1))
        for code: UInt16 in [124, 126, 124, 126, 124, 126] {
            view.keyDown(with: try key(code, repeated: true))
        }
        #expect(view.selection?.appKitRect == original.offsetBy(dx: 1, dy: 1))
        view.keyDown(with: try key(36))
        let selected = try #require(capture)
        #expect(selected.displayID == 9)
        #expect(RegionCaptureGeometry.sourceRect(
            selection: selected.appKitRect, displayAppKitBounds: selected.displayAppKitBounds
        ) == CGRect(x: 2, y: 0, width: 898, height: 598))
    }

    @Test func escapeOrPrivacyDismissalDiscardsTheWholeDisplaySelection() throws {
        let controller = RegionCaptureOverlayController()
        let view = overlay(10, CGRect(x: 0, y: 0, width: 1200, height: 700))
        var cancelled = 0
        var confirmed = 0
        for escape in [false, true] {
            controller.begin(in: [view], onConfirm: { _ in confirmed += 1 }, onCancel: { cancelled += 1 })
            controller.selectDisplay(at: CGPoint(x: 500, y: 100))
            #expect(view.selection != nil)
            if escape { view.keyDown(with: try key(53)) } else { controller.dismiss() }
            #expect(!controller.isActive && view.controller == nil && view.selection == nil)
            view.keyDown(with: try key(36))
            #expect(confirmed == 0)
            #expect(cancelled == (escape ? 1 : 0))
        }
    }

    @Test func missingDisplayNeverConfirmsAnEarlierSelection() throws {
        let controller = RegionCaptureOverlayController()
        let primary = overlay(1, CGRect(x: 0, y: 0, width: 1200, height: 700))
        let unavailable = overlay(kCGNullDirectDisplay, CGRect(x: -800, y: 0, width: 800, height: 600))
        var captures = 0
        var cancelled = 0
        controller.begin(in: [primary, unavailable], onConfirm: { _ in captures += 1 }, onCancel: { cancelled += 1 })
        controller.selectDisplay(at: CGPoint(x: 200, y: 300))
        #expect(primary.selection != nil)
        controller.selectDisplay(at: CGPoint(x: -200, y: 100))
        #expect(primary.selection == nil && unavailable.selection == nil)
        primary.keyDown(with: try key(36))
        #expect(captures == 0 && cancelled == 1 && !controller.isActive)
    }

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
            #expect(copy.text(.regionOverlayInstructions).contains("⌘A"))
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
