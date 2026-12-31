import AppKit
import Combine
import Foundation
import FuwaCore

enum FuwaMainRoute: Equatable {
    case pins
    case settings
    case guide
}

enum FuwaPermissionState: Equatable {
    case unknown
    case granted
    case denied

    static func fromPreflight(granted: Bool, previouslyRequested: Bool,
                              previous: Self? = nil) -> Self {
        if granted { return .granted }
        // A grant made in System Settings can predate Fuwa's first request.
        return previouslyRequested || previous == .granted || previous == .denied ? .denied : .unknown
    }
}

enum ShortcutRecordingPurpose: Hashable {
    case pin
    case visibility
    case regionCapture
}

struct FuwaNotice: Identifiable, Equatable {
    enum Kind: Equatable {
        case information
        case error
    }

    let id = UUID()
    let kind: Kind
    let message: String

    static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.id == rhs.id && lhs.kind == rhs.kind && lhs.message == rhs.message
    }
}

struct FuwaAppActions {
    typealias PinFrontWindowOperation = @MainActor () async throws -> Void

    /// Synchronously claims the target prepared for the menu, then returns
    /// the asynchronous capture work. Keeping the claim outside `Task` prevents
    /// a close event from discarding an operation the user already started.
    var beginPinFrontWindow: @MainActor () throws -> PinFrontWindowOperation = { {} }
    var showControls: @MainActor (UUID) -> Void = { _ in }
    var pinWindow: @MainActor (FuwaWindowChoice) async throws -> Void = { _ in }
    var replaceSource: @MainActor (UUID, FuwaWindowChoice) async throws -> Void = { _, _ in }
    var freeze: @MainActor (UUID) async throws -> Void = { _ in }
    var resume: @MainActor (UUID) async throws -> Void = { _ in }
    var updateCaptureQuality: @MainActor (UUID, CaptureQuality) -> Void = { _, _ in }
    var updatePinOptions: @MainActor (UUID, PinOptions) -> Void = { _, _ in }
    var updateReferenceScale: @MainActor (UUID, Double) -> Void = { _, _ in }
    var beginCropSelection: @MainActor (UUID) -> Void = { _ in }
    var arrangeReferences: @MainActor (ReferenceArrangementCorner) -> Void = { _ in }
    var applyBoardPreset: @MainActor (ReferenceBoardPreset) -> Void = { _ in }
    var undoBoardChange: @MainActor () -> Void = {}
    var redoBoardChange: @MainActor () -> Void = {}
    var togglePinsVisibility: @MainActor () async throws -> Void = {}
    var unpin: @MainActor (UUID) async throws -> Void = { _ in }
    var clearAll: @MainActor () async throws -> Void = {}
    var updateShortcut: @MainActor (KeyboardShortcut) async throws
        -> KeyboardShortcutRegistrationOutcome = { _ in .failed }
    var updateVisibilityShortcut: @MainActor (KeyboardShortcut) async throws
        -> KeyboardShortcutRegistrationOutcome = { _ in .failed }
    var updateRegionCaptureShortcut: @MainActor (KeyboardShortcut) async throws
        -> KeyboardShortcutRegistrationOutcome = { _ in .failed }
    var beginRegionCapture: @MainActor () -> Void = {}
    var updateLaunchAtLogin: @MainActor (Bool) async throws
        -> FuwaLaunchAtLoginState = { _ in .disabled }
    var openScreenRecordingSettings: @MainActor () -> Void = {}
    var requestScreenRecordingPermission: @MainActor () -> Void = {}
    var openLoginItemsSettings: @MainActor () -> Void = {}
    var checkForUpdates: @MainActor () -> Void = {}
    var downloadUpdate: @MainActor () -> Void = {}
    var cancelUpdate: @MainActor () -> Void = {}
    var installAndRelaunchUpdate: @MainActor () -> Void = {}
    var openLatestRelease: @MainActor () -> Void = {}
    var openMainWindow: @MainActor () -> Void = {}
    var showAbout: @MainActor () -> Void = {}
    var quit: @MainActor () -> Void = {}
}

@MainActor
final class AppModel: ObservableObject {
    let windowThumbnails = WindowThumbnailController()
    @Published private(set) var copy: FuwaCopy
    @Published private(set) var languagePreference: FuwaLanguagePreference
    @Published private(set) var keepInDock: Bool
    @Published private(set) var holdToHideEnabled: Bool
    let version: String

    @Published private(set) var pins: [PinSnapshot] = [] {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var route: FuwaMainRoute = .pins
    private(set) var replacementPinID: UUID?
    @Published private(set) var isChoosingWindow = false {
        didSet { if !isChoosingWindow { replacementPinID = nil } }
    }
    @Published private(set) var notice: FuwaNotice? {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var shortcut: KeyboardShortcut {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var shortcutIsActive: Bool {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var visibilityShortcut: KeyboardShortcut {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var visibilityShortcutIsActive: Bool {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var regionCaptureShortcut: KeyboardShortcut {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var regionCaptureShortcutIsActive: Bool {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var arePinsHidden = false {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var isTogglingVisibility = false
    @Published private(set) var isUpdatingVisibilityShortcut = false
    @Published private(set) var isUpdatingRegionShortcut = false
    @Published private(set) var isCapturingRegion = false
    @Published private(set) var launchAtLoginState: FuwaLaunchAtLoginState
    @Published private(set) var shouldOfferLoginItemsSettings: Bool
    @Published private(set) var screenRecordingPermission: FuwaPermissionState {
        didSet { onStatusPresentationChanged?() }
    }
    @Published private(set) var busyPinIDs = Set<UUID>()
    @Published private(set) var isPinningFrontWindow = false
    @Published private(set) var isClearingAll = false
    @Published private(set) var isUpdatingShortcut = false
    @Published private(set) var isUpdatingLaunchAtLogin = false
    @Published private(set) var softwareUpdate: SoftwareUpdateState

    var onKeepInDockChanged: ((Bool) -> Void)?
    var onHoldToHideEnabledChanged: ((Bool) -> Void)?
    var onLanguageChanged: ((FuwaLanguagePreference) -> Void)?
    var onStatusPresentationChanged: (() -> Void)?
    var onGuideDismissed: (() -> Void)?
    var onScreenRecordingRevoked: (() -> Void)?
    var onShortcutRecordingChanged: ((Bool) -> Void)?

    private var actions: FuwaAppActions
    private var captureRevision: UInt64 = 0
    private var permissionNoticeID: UUID?
    private var awaitingPermissionChange = false
    private var visibilityOperationCount = 0
    private var shortcutRecordingPurposes = Set<ShortcutRecordingPurpose>()
    private var pendingShortcutUpdates: [(purpose: ShortcutRecordingPurpose, shortcut: KeyboardShortcut)] = []

    init(
        copy: FuwaCopy? = nil,
        languagePreference: FuwaLanguagePreference = .system,
        keepInDock: Bool = true,
        holdToHideEnabled: Bool = false,
        version: String = "0.1.9",
        shortcut: KeyboardShortcut = .defaultPin,
        shortcutIsActive: Bool = true,
        visibilityShortcut: KeyboardShortcut = .defaultVisibility,
        visibilityShortcutIsActive: Bool = true,
        regionCaptureShortcut: KeyboardShortcut = .defaultRegionCapture,
        regionCaptureShortcutIsActive: Bool = true,
        launchAtLoginState: FuwaLaunchAtLoginState = .disabled,
        screenRecordingPermission: FuwaPermissionState = .unknown,
        actions: FuwaAppActions = FuwaAppActions()
    ) {
        self.copy = copy ?? FuwaCopy(language: languagePreference.resolved)
        self.languagePreference = languagePreference
        self.keepInDock = keepInDock
        self.holdToHideEnabled = holdToHideEnabled
        self.version = version
        self.shortcut = shortcut
        self.shortcutIsActive = shortcutIsActive
        self.visibilityShortcut = visibilityShortcut
        self.visibilityShortcutIsActive = visibilityShortcutIsActive
        self.regionCaptureShortcut = regionCaptureShortcut
        self.regionCaptureShortcutIsActive = regionCaptureShortcutIsActive
        self.launchAtLoginState = launchAtLoginState
        self.shouldOfferLoginItemsSettings = launchAtLoginState == .requiresApproval
        self.screenRecordingPermission = screenRecordingPermission
        softwareUpdate = .idle(currentVersion: version)
        self.actions = actions
        windowThumbnails.onAccessRevoked = { [weak self] in
            self?.report(PinCoordinatorError.screenRecordingRevoked)
        }
    }

    func setLanguage(_ preference: FuwaLanguagePreference) {
        languagePreference = preference
        copy = FuwaCopy(language: preference.resolved)
        onLanguageChanged?(preference)
        onStatusPresentationChanged?()
    }

    func setKeepInDock(_ enabled: Bool) {
        guard enabled != keepInDock else { return }
        keepInDock = enabled
        onKeepInDockChanged?(enabled)
    }

    func setHoldToHideEnabled(_ enabled: Bool) {
        guard enabled != holdToHideEnabled else { return }
        holdToHideEnabled = enabled
        onHoldToHideEnabledChanged?(enabled)
    }

    func setCaptureQuality(_ quality: CaptureQuality, for id: UUID) {
        guard !isClearingAll, !busyPinIDs.contains(id),
              let pin = pins.first(where: { $0.id == id }),
              pin.canAdjustQuality, pin.captureQuality != quality else { return }
        actions.updateCaptureQuality(id, quality)
    }

    func setPinOptions(_ options: PinOptions, for id: UUID) {
        guard !isClearingAll, !busyPinIDs.contains(id),
              let pin = pins.first(where: { $0.id == id }), pin.options != options else { return }
        actions.updatePinOptions(id, options)
    }

    func toggleReferenceLock(_ id: UUID) {
        guard let pin = pins.first(where: { $0.id == id }), pin.canShowControls,
              pin.options.presentationMode == .reference else { return }
        var options = pin.options
        options.isLocked.toggle()
        setPinOptions(options, for: id)
    }

    /// Quick switching never discards a user's crop or changes a region's source.
    func toggleReferenceMode(_ id: UUID) {
        guard let pin = pins.first(where: { $0.id == id }), pin.canShowControls,
              !pin.isRegionPin, pin.options.captureRegion == nil else { return }
        var options = pin.options
        options.presentationMode = options.presentationMode == .reference ? .followSource : .reference
        options.isLocked = false
        setPinOptions(options, for: id)
    }

    func setReferenceScale(_ scale: Double, for id: UUID) {
        guard !isClearingAll, !busyPinIDs.contains(id) else { return }
        actions.updateReferenceScale(id, scale)
    }

    func beginCropSelection(_ id: UUID) {
        guard !isClearingAll, !busyPinIDs.contains(id),
              let pin = pins.first(where: { $0.id == id }),
              pin.state == .live, !pin.isHidden else { return }
        actions.beginCropSelection(id)
    }

    var canArrangeReferences: Bool {
        !isClearingAll && pins.contains { $0.options.presentationMode == .reference }
    }

    func arrangeReferences(in corner: ReferenceArrangementCorner) {
        guard canArrangeReferences else { return }
        actions.arrangeReferences(corner)
    }

    var canGroupReferences: Bool {
        !isClearingAll && pins.filter { $0.options.presentationMode == .reference }.count >= 2
    }

    func applyBoardPreset(_ preset: ReferenceBoardPreset) {
        guard canGroupReferences else { return }
        actions.applyBoardPreset(preset)
    }

    func undoBoardChange() {
        actions.undoBoardChange()
    }

    func redoBoardChange() {
        actions.redoBoardChange()
    }

    func updatePinsVisibility(_ hidden: Bool) { arePinsHidden = hidden }

    func togglePinsVisibility() {
        guard !pins.isEmpty, !isClearingAll else { return }
        visibilityOperationCount += 1
        isTogglingVisibility = true
        notice = nil
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer {
                visibilityOperationCount -= 1
                isTogglingVisibility = visibilityOperationCount > 0
            }
            do { try await actions.togglePinsVisibility() }
            catch is CancellationError { return }
            catch PinCoordinatorError.operationCancelled { return }
            catch { presentError(error) }
        }
    }

    var statusItemAccessibilityLabel: String {
        if pins.isEmpty { return copy.text(.statusNoPins) }
        return arePinsHidden ? "Fuwa · \(copy.text(.pinsHiddenNote))" : copy.text(.statusPinned)
    }

    var hasPermissionWarning: Bool {
        screenRecordingPermission == .denied
    }

    var launchAtLogin: Bool {
        launchAtLoginState == .enabled || launchAtLoginState == .requiresApproval
    }

    func configure(actions: FuwaAppActions) {
        self.actions = actions
    }

    func setShortcutRecording(_ recording: Bool, for purpose: ShortcutRecordingPurpose) {
        let wasRecording = !shortcutRecordingPurposes.isEmpty
        if recording {
            shortcutRecordingPurposes.insert(purpose)
        } else {
            shortcutRecordingPurposes.remove(purpose)
        }
        let isRecording = !shortcutRecordingPurposes.isEmpty
        guard wasRecording != isRecording else { return }
        onShortcutRecordingChanged?(isRecording)
        if !isRecording { processPendingShortcutUpdates() }
    }

    func updateShortcutRegistrationStates(pin: Bool, visibility: Bool, region: Bool) {
        shortcutIsActive = pin
        visibilityShortcutIsActive = visibility
        regionCaptureShortcutIsActive = region
    }

    private func deferShortcutUpdateUntilRecordingEnds(
        _ shortcut: KeyboardShortcut,
        for purpose: ShortcutRecordingPurpose
    ) -> Bool {
        guard !shortcutRecordingPurposes.isEmpty else { return false }
        pendingShortcutUpdates.removeAll { $0.purpose == purpose }
        pendingShortcutUpdates.append((purpose, shortcut))
        return true
    }

    private func processPendingShortcutUpdates() {
        let pending = pendingShortcutUpdates
        pendingShortcutUpdates.removeAll()
        for update in pending {
            switch update.purpose {
            case .pin: proposeShortcut(update.shortcut)
            case .visibility: updateVisibilityShortcut(update.shortcut)
            case .regionCapture: updateRegionCaptureShortcut(update.shortcut)
            }
        }
    }

    func updatePins(_ snapshots: [PinSnapshot]) {
        pins = snapshots
        if let replacementPinID, !snapshots.contains(where: { $0.id == replacementPinID && $0.canReplaceSource }) {
            dismissWindowPicker()
        }
        if snapshots.isEmpty { arePinsHidden = false }

        let activeIDs = Set(snapshots.map(\.id))
        busyPinIDs.formIntersection(activeIDs)
    }

    func updatePermissions(
        screenRecording: FuwaPermissionState
    ) {
        if screenRecording == .granted {
            // ScreenCaptureKit can deny access before the preflight flag catches up.
            guard !awaitingPermissionChange else { return }
            if let permissionNoticeID, notice?.id == permissionNoticeID { notice = nil }
            permissionNoticeID = nil
            screenRecordingPermission = .granted
        } else {
            if screenRecordingPermission == .granted && screenRecording == .denied {
                presentError(PinCoordinatorError.screenRecordingRevoked)
            } else {
                screenRecordingPermission = screenRecording
            }
            awaitingPermissionChange = false
        }
    }

    func updateLaunchAtLoginState(_ state: FuwaLaunchAtLoginState) {
        let wasRequiresApproval = launchAtLoginState == .requiresApproval
        launchAtLoginState = state
        if state == .enabled {
            shouldOfferLoginItemsSettings = false
        } else if state == .requiresApproval {
            shouldOfferLoginItemsSettings = true
        } else if wasRequiresApproval {
            shouldOfferLoginItemsSettings = false
        }
    }

    func showPins() {
        if route == .guide { onGuideDismissed?() }
        route = .pins
    }

    func showSettings() {
        if route == .guide { onGuideDismissed?() }
        isChoosingWindow = false
        route = .settings
    }

    func showGuide() {
        isChoosingWindow = false
        route = .guide
    }

    func dismissNotice() {
        notice = nil
    }

    func report(_ error: Error) {
        presentError(error)
    }

    func chooseReplacement(for id: UUID) {
        guard !isChoosingWindow, !isPinningFrontWindow, !isClearingAll, !isCapturingRegion,
              !busyPinIDs.contains(id), pins.contains(where: { $0.id == id && $0.canReplaceSource }),
              !showSettingsIfCaptureDenied() else { return }
        showPins()
        replacementPinID = id
        isChoosingWindow = true
        openMainWindow()
    }

    func chooseWindow() {
        guard !isChoosingWindow, !isPinningFrontWindow, !isClearingAll, !isCapturingRegion else { return }
        if showSettingsIfCaptureDenied() { return }
        showPins()
        isChoosingWindow = true
        openMainWindow()
    }

    func setWindowPickerPresented(_ presented: Bool) {
        isChoosingWindow = presented && !isCapturingRegion
    }

    private func dismissWindowPicker() {
        windowThumbnails.stop()
        isChoosingWindow = false
    }

    /// Also invalidate work queued before the coordinator reserved a capture.
    func invalidateCaptureRequests() {
        captureRevision &+= 1
        isPinningFrontWindow = false
        isCapturingRegion = false
        dismissWindowPicker()
    }

    func openScreenRecordingSettings() {
        awaitingPermissionChange = false
        actions.openScreenRecordingSettings()
    }

    func showSettingsIfCaptureDenied() -> Bool {
        guard screenRecordingPermission == .denied else { return false }
        showSettings()
        openMainWindow()
        return true
    }

    func requestScreenRecordingPermission() {
        switch screenRecordingPermission {
        case .unknown: actions.requestScreenRecordingPermission()
        case .denied: openScreenRecordingSettings()
        case .granted: break
        }
    }

    func openLoginItemsSettings() {
        actions.openLoginItemsSettings()
    }

    func openLatestRelease() {
        actions.openLatestRelease()
    }

    func setSoftwareUpdateState(_ state: SoftwareUpdateState) {
        let phaseChanged = softwareUpdate.phase != state.phase
        softwareUpdate = state
        if phaseChanged {
            NSAccessibility.post(
                element: NSApp as Any,
                notification: .announcementRequested,
                userInfo: [
                    .announcement: softwareUpdateAnnouncement,
                    .priority: NSAccessibilityPriorityLevel.medium.rawValue
                ]
            )
        }
    }

    func checkForUpdates() {
        guard !softwareUpdate.isBusy, softwareUpdate.phase != .ready else { return }
        actions.checkForUpdates()
    }

    func downloadUpdate() {
        guard softwareUpdate.phase == .available else { return }
        actions.downloadUpdate()
    }

    func cancelUpdate() {
        guard softwareUpdate.canCancel || softwareUpdate.phase == .available else { return }
        actions.cancelUpdate()
    }

    func installAndRelaunchUpdate() {
        guard softwareUpdate.phase == .ready else { return }
        actions.installAndRelaunchUpdate()
    }

    private var softwareUpdateAnnouncement: String {
        switch softwareUpdate.phase {
        case .idle:
            return "\(copy.text(.version)) \(version)"
        case .checking:
            return copy.text(.checkingForUpdates)
        case .current:
            return copy.text(.upToDate)
        case .available:
            return [copy.text(.updateAvailable), softwareUpdate.availableVersion]
                .compactMap { $0 }
                .joined(separator: " ")
        case .downloading:
            return copy.text(.downloadingUpdate)
        case .extracting:
            return copy.text(.extractingUpdate)
        case .ready:
            return copy.text(.readyToInstall)
        case .installing:
            return copy.text(.installingUpdate)
        case .cancelled:
            return copy.text(.updateCancelled)
        case .failed:
            return softwareUpdate.errorMessage ?? copy.text(.updateFailedMessage)
        }
    }

    func openMainWindow() {
        actions.openMainWindow()
    }

    func showAbout() {
        actions.showAbout()
    }

    func quit() {
        actions.quit()
    }

    func pinFrontWindow() {
        guard !isPinningFrontWindow, !isClearingAll else { return }
        if showSettingsIfCaptureDenied() { return }
        isPinningFrontWindow = true
        notice = nil

        let operation: FuwaAppActions.PinFrontWindowOperation
        do {
            operation = try actions.beginPinFrontWindow()
        } catch {
            isPinningFrontWindow = false
            presentError(error)
            return
        }

        enqueueCapture(frontWindow: true, operation)
    }

    func showControls(_ id: UUID) { actions.showControls(id) }

    func replaceSource(_ id: UUID, with choice: FuwaWindowChoice) {
        guard isChoosingWindow, replacementPinID == id, !isPinningFrontWindow,
              !isCapturingRegion, !isClearingAll, !busyPinIDs.contains(id),
              screenRecordingPermission != .denied,
              pins.contains(where: { $0.id == id && $0.canReplaceSource }),
              !pins.contains(where: { $0.sourceWindowID == choice.id }) else { return }
        dismissWindowPicker()
        let revision = captureRevision
        performPinAction(id) { [weak self] actions in
            guard let self, captureRevision == revision,
                  pins.contains(where: { $0.id == id && $0.canReplaceSource }) else { return }
            try await actions.replaceSource(id, choice)
        }
    }

    func pinWindow(_ choice: FuwaWindowChoice) {
        guard !isPinningFrontWindow, !isClearingAll,
              !pins.contains(where: { $0.sourceWindowID == choice.id }) else { return }
        isPinningFrontWindow = true
        notice = nil
        enqueueCapture(frontWindow: true) { [pinWindow = actions.pinWindow] in
            try await pinWindow(choice)
        }
    }

    @discardableResult
    func enqueueCapture(frontWindow: Bool = false, _ operation: @escaping @MainActor () async throws -> Void)
        -> Task<Void, Never> {
        let revision = captureRevision
        return Task { @MainActor [weak self] in
            guard let self, revision == captureRevision else { return }
            defer {
                if frontWindow, revision == captureRevision { isPinningFrontWindow = false }
            }
            do { try await operation() }
            catch {
                if revision == captureRevision { presentError(error) }
            }
        }
    }

    /// The permission prompt can run a nested event loop. A privacy boundary
    /// before or during the prompt must not revive the original request.
    func captureWithPermissionRetry(
        request: @MainActor () -> Bool, operation: @MainActor () async throws -> Void
    ) async throws {
        guard screenRecordingPermission != .denied else {
            throw TargetResolutionError.screenRecordingPermissionDenied
        }
        let revision = captureRevision
        do {
            try await operation()
        } catch TargetResolutionError.screenRecordingPermissionDenied {
            guard revision == captureRevision else { throw PinCoordinatorError.operationCancelled }
            switch screenRecordingPermission {
            case .granted: throw PinCoordinatorError.screenRecordingRevoked
            case .denied: throw TargetResolutionError.screenRecordingPermissionDenied
            case .unknown: break
            }
            let retry = request()
            guard revision == captureRevision else { throw PinCoordinatorError.operationCancelled }
            guard retry else { throw TargetResolutionError.screenRecordingPermissionDenied }
            try await operation()
        }
    }

    func freeze(_ id: UUID) {
        performPinAction(id) { actions in
            try await actions.freeze(id)
        }
    }

    func resume(_ id: UUID) {
        performPinAction(id) { actions in
            try await actions.resume(id)
        }
    }

    func unpin(_ id: UUID) {
        performPinAction(id) { actions in
            try await actions.unpin(id)
        }
    }

    func clearAll() {
        guard !isClearingAll, !pins.isEmpty else { return }
        isClearingAll = true
        notice = nil

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { isClearingAll = false }
            do {
                try await actions.clearAll()
            } catch {
                presentError(error)
            }
        }
    }

    func proposeShortcut(_ proposed: KeyboardShortcut) {
        guard !deferShortcutUpdateUntilRecordingEnds(proposed, for: .pin) else { return }
        guard !isUpdatingShortcut else { return }

        let update: KeyboardShortcutUpdate
        do {
            update = try KeyboardShortcutUpdate(previous: shortcut, proposed: proposed)
        } catch {
            notice = FuwaNotice(kind: .error, message: copy.text(.invalidShortcut))
            return
        }

        isUpdatingShortcut = true
        notice = nil
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { isUpdatingShortcut = false }

            do {
                let outcome = try await actions.updateShortcut(proposed)
                shortcut = update.resolvedValue(after: outcome)
                switch outcome {
                case .registered:
                    shortcutIsActive = true
                case .conflict:
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutConflict))
                case .failed:
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutFailed))
                case .inactive:
                    shortcutIsActive = false
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutInactive))
                }
            } catch {
                shortcut = update.rolledBackValue
                presentError(error)
            }
        }
    }

    func updateVisibilityShortcut(_ proposed: KeyboardShortcut) {
        guard !deferShortcutUpdateUntilRecordingEnds(proposed, for: .visibility) else { return }
        guard !isUpdatingVisibilityShortcut else { return }
        let update: KeyboardShortcutUpdate
        do {
            update = try KeyboardShortcutUpdate(previous: visibilityShortcut, proposed: proposed)
        } catch {
            notice = FuwaNotice(kind: .error, message: copy.text(.invalidShortcut))
            return
        }
        isUpdatingVisibilityShortcut = true
        notice = nil
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { isUpdatingVisibilityShortcut = false }
            do {
                let outcome = try await actions.updateVisibilityShortcut(proposed)
                visibilityShortcut = update.resolvedValue(after: outcome)
                switch outcome {
                case .registered: visibilityShortcutIsActive = true
                case .conflict:
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutConflict))
                case .failed:
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutFailed))
                case .inactive:
                    visibilityShortcutIsActive = false
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutInactive))
                }
            } catch {
                visibilityShortcut = update.rolledBackValue
                presentError(error)
            }
        }
    }

    func beginRegionCapture() {
        guard !isCapturingRegion, !isPinningFrontWindow, !isClearingAll else { return }
        if showSettingsIfCaptureDenied() { return }
        if isChoosingWindow { dismissWindowPicker() }
        notice = nil
        actions.beginRegionCapture()
    }

    func setRegionCaptureOverlayActive(_ active: Bool) {
        isCapturingRegion = active
    }

    func updateRegionCaptureShortcut(_ proposed: KeyboardShortcut) {
        guard !deferShortcutUpdateUntilRecordingEnds(proposed, for: .regionCapture) else { return }
        guard !isUpdatingRegionShortcut else { return }
        let update: KeyboardShortcutUpdate
        do {
            update = try KeyboardShortcutUpdate(previous: regionCaptureShortcut, proposed: proposed)
        } catch {
            notice = FuwaNotice(kind: .error, message: copy.text(.invalidShortcut))
            return
        }
        isUpdatingRegionShortcut = true
        notice = nil
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { isUpdatingRegionShortcut = false }
            do {
                let outcome = try await actions.updateRegionCaptureShortcut(proposed)
                regionCaptureShortcut = update.resolvedValue(after: outcome)
                switch outcome {
                case .registered: regionCaptureShortcutIsActive = true
                case .conflict:
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutConflict))
                case .failed:
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutFailed))
                case .inactive:
                    regionCaptureShortcutIsActive = false
                    notice = FuwaNotice(kind: .error, message: copy.text(.shortcutInactive))
                }
            } catch {
                regionCaptureShortcut = update.rolledBackValue
                presentError(error)
            }
        }
    }

    func setLaunchAtLogin(_ enabled: Bool) {
        guard !isUpdatingLaunchAtLogin, enabled != launchAtLogin else { return }
        let previous = launchAtLoginState
        isUpdatingLaunchAtLogin = true
        notice = nil

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { isUpdatingLaunchAtLogin = false }
            do {
                let actualState = try await actions.updateLaunchAtLogin(enabled)
                launchAtLoginState = actualState
                if actualState == .requiresApproval {
                    shouldOfferLoginItemsSettings = true
                    notice = FuwaNotice(
                        kind: .information,
                        message: copy.text(.launchAtLoginApproval)
                    )
                } else {
                    shouldOfferLoginItemsSettings = false
                }
            } catch {
                launchAtLoginState = previous
                if let loginError = error as? LaunchAtLoginError {
                    switch loginError {
                    case .requiresApproval, .registrationFailed:
                        shouldOfferLoginItemsSettings = true
                    case .notInApplications:
                        shouldOfferLoginItemsSettings = false
                    }
                }
                presentError(error)
            }
        }
    }

    private func performPinAction(
        _ id: UUID,
        operation: @escaping @MainActor (FuwaAppActions) async throws -> Void
    ) {
        guard !isClearingAll, pins.contains(where: { $0.id == id }), !busyPinIDs.contains(id) else { return }
        busyPinIDs.insert(id)
        notice = nil
        let currentActions = actions

        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { busyPinIDs.remove(id) }
            do {
                try await operation(currentActions)
            } catch {
                presentError(error)
            }
        }
    }

    private func presentError(_ error: Error) {
        // Clearing pins or superseding work normally cancels in-flight actions.
        // Their late completion must not create a failure or replace a newer notice.
        if error is CancellationError { return }
        if case PinCoordinatorError.operationCancelled = error { return }
        if case PinCoordinatorError.screenRecordingRevoked = error {
            awaitingPermissionChange = true
            invalidateCaptureRequests()
            screenRecordingPermission = .denied
            onScreenRecordingRevoked?()
        }
        notice = FuwaNotice(
            kind: .error,
            message: FuwaErrorMessage.localizedDescription(
                for: error,
                language: copy.language
            )
        )
        if CaptureAccess.wasLost(error) { permissionNoticeID = notice?.id }
    }
}
