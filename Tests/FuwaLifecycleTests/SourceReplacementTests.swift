import AppKit
import FuwaCore
import Testing
@testable import Fuwa

@MainActor
@Suite(.serialized)
struct SourceReplacementTests {
    private func pin(_ source: CGWindowID, _ state: PinState = .frozen(.sourceClosed)) -> PinSnapshot {
        PinSnapshot(id: UUID(), sourceWindowID: source, applicationName: "Editor", bundleIdentifier: nil,
                    windowTitle: "Report.md", state: state, errorMessage: nil)
    }

    private func choice(_ source: CGWindowID) throws -> FuwaWindowChoice {
        let display = CGRect(x: 0, y: 0, width: 1280, height: 800)
        let space = try DisplayCoordinateSpace(primaryDisplayBounds: display, activeDisplayBounds: [display])
        let descriptor = WindowDescriptor(id: source, ownerPID: 42, bounds: display)
        return FuwaWindowChoice(title: "Report.md", applicationName: "Editor", bundleIdentifier: nil,
                                intent: .init(descriptor: descriptor, coordinateSpace: space))
    }

    private func model(_ pins: [PinSnapshot]) -> AppModel {
        var actions = FuwaAppActions()
        actions.pinWindow = { _ in Issue.record("A replacement must never create a new pin") }
        actions.replaceSource = { _, _ in Issue.record("Unexpected replacement") }
        actions.requestScreenRecordingPermission = { Issue.record("Unexpected permission request") }
        let model = AppModel(screenRecordingPermission: .granted, actions: actions)
        model.updatePins(pins)
        return model
    }

    @Test func onlyVisibleClosedWindowPinsOfferReplacement() {
        let closed = pin(1)
        var hidden = pin(2)
        hidden.isHidden = true
        var region = pin(3)
        region.isRegionPin = true
        let others = [hidden, region, pin(4, .live), pin(5, .frozen(.manual)), pin(6, .frozen(.captureInterrupted))]
        let model = model([closed] + others)
        #expect(closed.canReplaceSource)
        for other in others {
            #expect(!other.canReplaceSource)
            model.chooseReplacement(for: other.id)
            #expect(!model.isChoosingWindow && model.replacementPinID == nil)
        }
    }

    @Test func menuReplacesOnlyTheChosenPinOnceDespiteMatchingTitles() async throws {
        let app = NSApplication.shared
        let first = pin(1), second = pin(2), choice = try choice(3)
        var replacements: [UUID] = []
        var actions = FuwaAppActions()
        actions.pinWindow = { _ in Issue.record("Replacement created a new pin") }
        actions.replaceSource = { id, selected in
            #expect(selected.id == choice.id)
            replacements.append(id)
        }
        let model = AppModel(screenRecordingPermission: .granted, actions: actions)
        model.updatePins([second, first, pin(4, .live)])
        let controller = StatusBarController(model: model, statusItem: nil)
        defer { controller.invalidate() }
        let items = controller.makeMenu().items.flatMap { $0.submenu?.items ?? [] }.filter {
            $0.identifier?.rawValue == FuwaString.replaceSource.rawValue && $0.isEnabled
        }
        try #require(items.count == 2)
        let item = try #require(items.first { $0.representedObject as? UUID == second.id })
        let action = try #require(item.action)
        #expect(app.sendAction(action, to: item.target, from: item))
        try #require(model.isChoosingWindow && model.replacementPinID == second.id)
        model.replaceSource(first.id, with: choice)
        #expect(model.replacementPinID == second.id)
        model.replaceSource(second.id, with: choice)
        model.replaceSource(second.id, with: choice)
        await model.enqueueCapture {}.value
        #expect(replacements == [second.id])
        #expect(!model.isChoosingWindow && model.replacementPinID == nil)
        #expect(model.busyPinIDs.isEmpty && model.notice == nil)
    }

    enum Invalidation: CaseIterable, Sendable { case cancelled, hidden, removed, revoked }

    @Test(arguments: Invalidation.allCases)
    func staleSelectionCannotChangeOrCreateAPin(after event: Invalidation) async throws {
        var closed = pin(1)
        let model = model([closed])
        model.chooseReplacement(for: closed.id)
        try #require(model.replacementPinID == closed.id)
        switch event {
        case .cancelled: model.setWindowPickerPresented(false)
        case .hidden:
            closed.isHidden = true
            model.updatePins([closed])
        case .removed: model.updatePins([])
        case .revoked: model.updatePermissions(screenRecording: .denied)
        }
        #expect(!model.isChoosingWindow && model.replacementPinID == nil)
        let notice = model.notice
        model.replaceSource(closed.id, with: try choice(2))
        await model.enqueueCapture {}.value
        #expect(model.busyPinIDs.isEmpty && model.notice == notice)
    }

    @Test func sourcePinnedWhilePickerWasOpenIsRejected() async throws {
        let closed = pin(1)
        let model = model([closed])
        model.chooseReplacement(for: closed.id)
        model.updatePins([pin(2, .live), closed])
        try #require(model.replacementPinID == closed.id)
        model.replaceSource(closed.id, with: try choice(2))
        await model.enqueueCapture {}.value
        #expect(model.busyPinIDs.isEmpty && !model.isPinningFrontWindow)
    }

    @Test func revocationBetweenSelectionAndQueuedCaptureCancelsReplacement() async throws {
        let closed = pin(1)
        let model = model([closed])
        model.chooseReplacement(for: closed.id)
        model.replaceSource(closed.id, with: try choice(2))
        model.updatePermissions(screenRecording: .denied)
        let notice = model.notice
        await model.enqueueCapture {}.value
        #expect(model.busyPinIDs.isEmpty && !model.isPinningFrontWindow)
        #expect(model.screenRecordingPermission == .denied && model.notice == notice)
    }
}
