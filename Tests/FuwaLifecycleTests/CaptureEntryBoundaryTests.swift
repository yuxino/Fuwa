import AppKit
import FuwaCore
import Testing
@testable import Fuwa

@MainActor
@Suite(.serialized)
struct CaptureEntryBoundaryTests {
    @Test func regionShortcutStopsPickerBeforeOpeningOverlay() {
        let model = AppModel()
        var starts = 0
        var actions = FuwaAppActions()
        actions.beginRegionCapture = { [weak model] in
            starts += 1
            #expect(model?.isChoosingWindow == false)
            #expect(model?.windowThumbnails.isActive == false)
            model?.setRegionCaptureOverlayActive(true)
        }
        model.configure(actions: actions)
        model.chooseWindow()
        model.windowThumbnails.start(observesPrivacy: false)
        defer { model.windowThumbnails.stop() }
        #expect(model.isChoosingWindow && model.windowThumbnails.isActive)
        model.beginRegionCapture()
        #expect(starts == 1 && model.isCapturingRegion)
        model.chooseWindow()
        #expect(!model.isChoosingWindow)
    }

    @Test func blockedRegionShortcutPreservesPicker() {
        var actions = FuwaAppActions()
        actions.beginRegionCapture = { Issue.record("A busy picker must not switch to an overlay") }
        let model = AppModel(actions: actions)
        model.chooseWindow()
        model.windowThumbnails.start(observesPrivacy: false)
        model.pinFrontWindow()
        model.beginRegionCapture()
        #expect(model.isChoosingWindow && model.windowThumbnails.isActive)
        model.invalidateCaptureRequests()
        #expect(!model.isChoosingWindow && !model.windowThumbnails.isActive)
    }

    @Test func globallyAssignedSelectAllOnlySelectsWhileOverlayIsOpen() {
        let shortcut = KeyboardShortcut(keyCode: 0, keyLabel: "A", modifiers: [.command])
        let controller = RegionCaptureOverlayController()
        let screen = CGRect(x: -32768, y: -32768, width: 65536, height: 65536)
        let view = RegionCaptureOverlayView(frame: CGRect(origin: .zero, size: screen.size))
        view.screenFrame = screen
        view.displayID = 33
        var starts = 0
        var confirmations = 0
        let model = AppModel(regionCaptureShortcut: shortcut)
        var actions = FuwaAppActions()
        actions.beginRegionCapture = { [weak model] in
            starts += 1
            model?.setRegionCaptureOverlayActive(true)
            controller.begin(in: [view], onConfirm: { _ in confirmations += 1 },
                             onCancel: { [weak model] in model?.setRegionCaptureOverlayActive(false) })
        }
        model.configure(actions: actions)
        func pressShortcut() {
            if !controller.handleGlobalShortcut(model.regionCaptureShortcut) { model.beginRegionCapture() }
        }
        pressShortcut()
        #expect(starts == 1 && view.selection == nil)
        #expect(!controller.handleGlobalShortcut(nil))
        for other in [KeyboardShortcut.defaultPin, .defaultVisibility, .defaultRegionCapture,
                      .init(keyCode: 0, keyLabel: "A", modifiers: [.command, .shift]),
                      .init(keyCode: 0, keyLabel: "Q", modifiers: [.command])] {
            #expect(!controller.handleGlobalShortcut(other))
            #expect(view.selection == nil)
        }
        pressShortcut()
        #expect(view.selection?.appKitRect == screen)
        #expect(starts == 1 && confirmations == 0)
        controller.cancelSelection()
        pressShortcut()
        #expect(starts == 2 && view.selection == nil)
        controller.cancelSelection()
    }

    @Test(arguments: [false, true])
    func privacyBoundaryPrecedesQueuedPin(picker: Bool) async throws {
        let model = AppModel()
        var captures = 0
        var actions = FuwaAppActions()
        actions.beginPinFrontWindow = { { captures += 1 } }
        actions.pinWindow = { _ in captures += 1 }
        model.configure(actions: actions)
        let display = CGRect(x: 0, y: 0, width: 1280, height: 800)
        let space = try DisplayCoordinateSpace(primaryDisplayBounds: display, activeDisplayBounds: [display])
        let descriptor = WindowDescriptor(id: 17, ownerPID: 42, bounds: display)
        let choice = FuwaWindowChoice(title: "Test", applicationName: "Preview", bundleIdentifier: nil,
            intent: .init(descriptor: descriptor, coordinateSpace: space))
        func enqueue() {
            if picker { model.pinWindow(choice) } else { model.pinFrontWindow() }
        }
        enqueue()
        #expect(model.isPinningFrontWindow && captures == 0)
        model.invalidateCaptureRequests()
        model.updatePins([])
        await settle { !model.isPinningFrontWindow }
        #expect(captures == 0)
        #expect(model.notice == nil)
        enqueue()
        await settle { !model.isPinningFrontWindow }
        #expect(captures == 1)
    }

    @Test func queuedShortcutAndRegionDoNotCrossPrivacyBoundary() async {
        let model = AppModel()
        var captures = 0
        let shortcut = model.enqueueCapture { captures += 1 }
        let region = model.enqueueCapture { captures += 1 }
        model.invalidateCaptureRequests()
        await shortcut.value
        await region.value
        #expect(captures == 0)
        await model.enqueueCapture { captures += 1 }.value
        #expect(captures == 1)
    }

    @Test(arguments: [false, true])
    func privacyBoundaryPreventsPermissionRetry(duringPrompt: Bool) async {
        let model = AppModel()
        var attempts = 0
        var prompts = 0
        do {
            try await model.captureWithPermissionRetry(request: {
                prompts += 1
                if duringPrompt { model.invalidateCaptureRequests() }
                return true
            }) {
                attempts += 1
                if !duringPrompt { model.invalidateCaptureRequests() }
                throw TargetResolutionError.screenRecordingPermissionDenied
            }
            Issue.record("A stale request must be cancelled")
        } catch PinCoordinatorError.operationCancelled {
            #expect(attempts == 1)
            #expect(prompts == (duringPrompt ? 1 : 0))
        } catch {
            Issue.record("Unexpected failure: \(error)")
        }
    }

    @Test(arguments: [false, true])
    func uninterruptedPermissionDecisionRetriesAtMostOnce(allowed: Bool) async {
        let model = AppModel()
        var attempts = 0
        var prompts = 0
        do {
            try await model.captureWithPermissionRetry(request: {
                prompts += 1
                return allowed
            }) {
                attempts += 1
                if attempts == 1 { throw TargetResolutionError.screenRecordingPermissionDenied }
            }
            #expect(allowed)
        } catch TargetResolutionError.screenRecordingPermissionDenied {
            #expect(!allowed)
        } catch {
            Issue.record("Unexpected failure: \(error)")
        }
        #expect(attempts == (allowed ? 2 : 1) && prompts == 1)
    }

    @Test(arguments: [FuwaPermissionState.granted, .denied])
    func knownPermissionDoesNotPromptAgainAfterAccessIsLost(_ previous: FuwaPermissionState) async {
        let model = AppModel(screenRecordingPermission: previous)
        var requests = 0
        var attempts = 0
        await model.enqueueCapture {
            try await model.captureWithPermissionRetry(request: {
                requests += 1
                return true
            }) {
                attempts += 1
                throw TargetResolutionError.screenRecordingPermissionDenied
            }
        }.value
        #expect(requests == 0)
        #expect(attempts == (previous == .granted ? 1 : 0))
        #expect(model.screenRecordingPermission == .denied)
        #expect(model.notice != nil)
    }

    @Test func refusalDismissesThePickerAndRoutesTheNextActionToSettings() throws {
        let app = NSApplication.shared
        var requests = 0
        var settings = 0
        var actions = FuwaAppActions()
        actions.requestScreenRecordingPermission = { requests += 1 }
        actions.openScreenRecordingSettings = { settings += 1 }
        let model = AppModel(screenRecordingPermission: .granted, actions: actions)
        let controller = StatusBarController(model: model, statusItem: nil)
        defer { controller.invalidate() }
        func select(_ key: FuwaString) throws {
            let item = try #require(controller.makeMenu().items.first { $0.identifier?.rawValue == key.rawValue })
            try #require(item.isEnabled)
            let action = try #require(item.action)
            #expect(item.target === controller)
            #expect(app.sendAction(action, to: item.target, from: item))
        }
        try select(.chooseWindow)
        #expect(model.isChoosingWindow)
        model.windowThumbnails.onAccessRevoked?()
        #expect(!model.isChoosingWindow)
        #expect(model.screenRecordingPermission == .denied)
        #expect(model.notice != nil)
        #expect(settings == 0 && requests == 0)
        model.updatePermissions(screenRecording: .granted)
        try select(.chooseWindow)
        #expect(model.route == .settings && !model.isChoosingWindow)
        #expect(model.screenRecordingPermission == .denied)
        try select(.settings)
        #expect(model.route == .settings)
        model.requestScreenRecordingPermission()
        #expect(settings == 1 && requests == 0)
        model.updatePermissions(screenRecording: .granted)
        #expect(model.screenRecordingPermission == .granted)
        #expect(model.notice == nil)
        model.requestScreenRecordingPermission()
        #expect(settings == 1 && requests == 0)
    }

    @Test func deniedMenuActionsShowRecoveryWithoutResolvingACaptureTarget() throws {
        var opened = 0
        var actions = FuwaAppActions()
        actions.openMainWindow = { opened += 1 }
        actions.beginPinFrontWindow = {
            Issue.record("A refused pin must not resolve a target")
            return {}
        }
        actions.beginRegionCapture = { Issue.record("The overlay must stay closed") }
        actions.requestScreenRecordingPermission = { Issue.record("Do not prompt again") }
        actions.openScreenRecordingSettings = { Issue.record("Only an explicit permission action should leave Fuwa") }
        let model = AppModel(screenRecordingPermission: .denied, actions: actions)
        let controller = StatusBarController(model: model, statusItem: nil)
        defer { controller.invalidate() }
        for key in [FuwaString.chooseWindow, .selectRegion, .pinFrontWindow] {
            model.showPins()
            let previous = opened
            let item = try #require(controller.makeMenu().items.first { $0.identifier?.rawValue == key.rawValue })
            let action = try #require(item.action)
            #expect(item.isEnabled)
            #expect(NSApplication.shared.sendAction(action, to: item.target, from: item))
            #expect(model.route == .settings && opened == previous + 1)
            #expect(!model.isPinningFrontWindow && !model.isChoosingWindow && !model.isCapturingRegion)
        }
    }

    @Test func revokingAPreexistingGrantNeverBecomesAFirstRequest() {
        var revocations = 0
        let model = AppModel(screenRecordingPermission: .granted)
        model.onScreenRecordingRevoked = { revocations += 1 }
        #expect(FuwaPermissionState.fromPreflight(granted: false, previouslyRequested: false) == .unknown)
        for _ in 0..<2 {
            model.updatePermissions(screenRecording: .fromPreflight(
                granted: false, previouslyRequested: false, previous: model.screenRecordingPermission
            ))
        }
        #expect(model.screenRecordingPermission == .denied && revocations == 1)
        model.report(PinCoordinatorError.pinNotFound)
        let laterNotice = model.notice
        model.updatePermissions(screenRecording: .granted)
        #expect(model.screenRecordingPermission == .granted && model.notice == laterNotice)
    }

    @Test func interruptedCaptureCannotOverwriteNewerState() async {
        let model = AppModel()
        var finishNewRequest: CheckedContinuation<Void, Never>?
        var actions = FuwaAppActions()
        actions.beginPinFrontWindow = { { await withCheckedContinuation { finishNewRequest = $0 } } }
        model.configure(actions: actions)
        let stale = model.enqueueCapture(frontWindow: true) {
            model.invalidateCaptureRequests()
            model.pinFrontWindow()
            throw TargetResolutionError.screenRecordingPermissionDenied
        }
        await stale.value
        await settle { finishNewRequest != nil }
        #expect(model.notice == nil && model.isPinningFrontWindow)
        finishNewRequest?.resume()
        await settle { !model.isPinningFrontWindow }
    }

    private func settle(until condition: () -> Bool) async {
        let deadline = ContinuousClock.now.advanced(by: .seconds(2))
        while !condition(), ContinuousClock.now < deadline {
            try? await Task.sleep(for: .milliseconds(5))
        }
        #expect(condition())
    }
}
