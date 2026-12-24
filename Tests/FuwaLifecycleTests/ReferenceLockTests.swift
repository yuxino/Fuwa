import AppKit
import FuwaCore
import Testing
@testable import Fuwa

@Suite(.serialized)
@MainActor
struct ReferenceLockTests {
    @Test func locksAreOptInAndPreserveCrops() throws {
        var options = try JSONDecoder().decode(PinOptions.self, from: Data(#"{"presentationMode":"reference"}"#.utf8))
        #expect(options.acceptsReferenceInput && !options.isLocked)
        options.captureRegion = .init(x: 0, y: 0.5, width: 1, height: 0.5)
        options.isLocked = true
        #expect(!options.acceptsReferenceInput)
        #expect(try JSONDecoder().decode(PinOptions.self, from: JSONEncoder().encode(options)) == options)
        #expect(!PinOptions().acceptsReferenceInput)
    }

    @Test func menuAndListCanRestoreLockedPicturesInAllLanguages() throws {
        _ = NSApplication.shared
        for language in FuwaLanguage.allCases {
            let copy = FuwaCopy(language: language)
            var updates: [PinOptions] = []
            var actions = FuwaAppActions()
            actions.updatePinOptions = { _, options in updates.append(options) }
            let model = AppModel(copy: copy, actions: actions)
            var pin = PinSnapshot(id: UUID(), sourceWindowID: 111, applicationName: "Test",
                                  bundleIdentifier: nil, windowTitle: "Demo", state: .live, errorMessage: nil)
            model.updatePins([pin])
            model.toggleReferenceLock(pin.id)
            #expect(updates.isEmpty)
            model.toggleReferenceMode(pin.id)
            pin.options = try #require(updates.last)
            #expect(pin.options.acceptsReferenceInput)
            model.updatePins([pin])
            model.toggleReferenceLock(pin.id)
            pin.options = try #require(updates.last)
            #expect(pin.options.isLocked)
            pin.options.captureRegion = .init(x: 0, y: 0.5, width: 1, height: 0.5)
            model.updatePins([pin])
            model.toggleReferenceMode(pin.id)
            #expect(updates.count == 2)
            #expect(pin.statusTitle(copy).contains(copy.text(.lockedReference)))
            let controller = StatusBarController(model: model, statusItem: nil)
            defer { controller.invalidate() }
            let submenu = try #require(controller.makeMenu().items.first(where: { $0.title == "Test — Demo" })?.submenu)
            let unlock = try #require(submenu.items.firstIndex { $0.title == copy.text(.unlockReference) })
            submenu.performActionForItem(at: unlock)
            #expect(updates.last?.isLocked == false)
            #expect(updates.last?.captureRegion == pin.options.captureRegion)
            pin.isRegionPin = true
            pin.options.captureRegion = nil
            model.updatePins([pin])
            model.toggleReferenceMode(pin.id)
            #expect(updates.count == 3)
            model.updatePinsVisibility(true)
            #expect(model.statusItemAccessibilityLabel.contains(copy.text(.pinsHiddenNote)))
            model.updatePins([])
            #expect(model.statusItemAccessibilityLabel == copy.text(.statusNoPins))
        }
    }
}
