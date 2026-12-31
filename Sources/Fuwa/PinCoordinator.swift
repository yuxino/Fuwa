import AppKit
import CoreGraphics
import Foundation
import FuwaCore

enum PinCoordinatorError: LocalizedError {
    case pinNotFound
    case operationCancelled
    case pinLimitReached(maximum: Int)
    case screenRecordingRevoked

    var errorDescription: String? {
        switch self {
        case .pinNotFound:
            "This pin is no longer available."
        case .operationCancelled:
            "The pin operation was cancelled."
        case .pinLimitReached(let maximum):
            "Fuwa keeps up to \(maximum) windows pinned at once. Unpin one before adding another."
        case .screenRecordingRevoked:
            "Screen Recording permission was removed. Fuwa cleared every captured frame."
        }
    }
}

@MainActor
final class PinCoordinator {
    static let maximumPinCount = 8

    weak var presentationModel: AppModel?
    var onPinsChanged: (([PinSnapshot]) -> Void)?
    var onFailure: ((Error) -> Void)?
    var onVisibilityChanged: ((Bool) -> Void)?
    /// Persists an explicitly changed frame-rate preference for this source app.
    var onOptionsChanged: ((PinSnapshot) -> Void)?
    var frameRateForApplication: ((String?) -> PinFrameRate)?

    private let resolver = TargetResolver()
    private var displayObserver: NSObjectProtocol?
    private var applicationObserver: NSObjectProtocol?
    private let tracker: WindowTracker
    private let visibilityReconciler = PinVisibilityReconciler()
    private var visibilityPolicy: PinVisibilityPolicy
    private var sessionsByID: [UUID: PinSession] = [:]
    // Derive the index from the (at most eight) committed sources. A pending
    // replacement owns no extra slot and commits only on its first frame.
    private var sessionIDByWindowID: [CGWindowID: UUID] {
        Dictionary(uniqueKeysWithValues: sessionsByID.values.filter { !$0.isRegionPin }.map { ($0.sourceWindowID, $0.id) })
    }

    private func isReplacing(with windowID: CGWindowID) -> Bool {
        sessionsByID.values.contains { $0.pendingSourceWindowID == windowID }
    }

    private var regionIDs = Set<UUID>()
    private var insertionOrder: [UUID] = []
    private var pendingPinRequests = PendingPinRequests()
    private var pendingSessionOperations = Set<UUID>()
    private var operationGeneration: UInt64 = 0
    private var boardWorkspace = ReferenceBoardWorkspace()
    private var boardHistory = ReferenceBoardHistory()
    private let boardChrome = ReferenceBoardChromeController()
    private var boardDrag: ReferenceBoardDragSession?
    private var boardPointerResize: ReferenceBoardPointerHit?
    private var undoMonitor: Any?
    var canUndoBoardChange: Bool { boardHistory.canUndo }
    var canRedoBoardChange: Bool { boardHistory.canRedo }

    init() {
        tracker = WindowTracker()
        let frontmostApplication = NSWorkspace.shared.frontmostApplication
        visibilityPolicy = PinVisibilityPolicy(
            activeApplicationBundleIdentifier: frontmostApplication?.processIdentifier == ProcessInfo.processInfo.processIdentifier
                ? nil : frontmostApplication?.bundleIdentifier,
            ownBundleIdentifier: Bundle.main.bundleIdentifier
        )
        tracker.trackedWindowIDs = { [weak self] in
            guard let self else { return [] }
            return Set(self.sessionsByID.values.compactMap {
                $0.needsWindowTracking ? $0.sourceWindowID : nil
            })
        }
        tracker.onInventory = { [weak self] inventory in
            self?.reconcileSessions(with: inventory)
        }
        tracker.onError = { [weak self] error in
            self?.onFailure?(error)
        }
        configureBoardChrome()
        undoMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)
            let characters = event.charactersIgnoringModifiers
            let handled = MainActor.assumeIsolated {
                guard let self else { return false }
                return self.handleBoardUndoKey(flags: flags, characters: characters)
            }
            return handled ? nil : event
        }
        displayObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                for session in self.sessionsByID.values {
                    session.reconcileDisplayArrangement()
                }
                self.reclampBoardsToDisplays()
            }
        }
        applicationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil, queue: .main
        ) { [weak self] notification in
            guard let application = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication else { return }
            let bundleIdentifier = application.bundleIdentifier
            let processIdentifier = application.processIdentifier
            MainActor.assumeIsolated {
                guard let self,
                      self.visibilityPolicy.applicationActivated(
                        bundleIdentifier: bundleIdentifier,
                        isFuwa: processIdentifier == ProcessInfo.processInfo.processIdentifier
                      ) else { return }
                self.prepareRequiredSuppression()
                self.requestVisibilityUpdate()
            }
        }
        refreshBoardChrome()
    }

    isolated deinit {
        if let displayObserver { NotificationCenter.default.removeObserver(displayObserver) }
        if let applicationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(applicationObserver)
        }
        if let undoMonitor { NSEvent.removeMonitor(undoMonitor) }
        visibilityReconciler.invalidate()
        boardChrome.removeAll()
    }

    var snapshots: [PinSnapshot] {
        insertionOrder.reversed().compactMap { sessionsByID[$0]?.snapshot }
    }

    var pinCount: Int {
        sessionsByID.count
    }

    var arePinsHidden: Bool {
        visibilityPolicy.arePinsHidden
    }

    func togglePinsVisibility() async throws {
        guard !sessionsByID.isEmpty else { return }
        setPinsHidden(!arePinsHidden)
        try await reconcileVisibility()
    }

    func setPinsTemporarilyHidden(_ hidden: Bool) {
        let hidden = hidden && !sessionsByID.isEmpty
        guard visibilityPolicy.arePinsTemporarilyHidden != hidden else { return }
        visibilityPolicy.arePinsTemporarilyHidden = hidden
        if hidden { prepareRequiredSuppression() }
        refreshBoardChrome()
        requestVisibilityUpdate()
    }

    func setOptions(_ options: PinOptions, for id: UUID) {
        guard let session = sessionsByID[id] else { return }
        let wasReference = session.options.presentationMode == .reference
        session.setOptions(options)
        if wasReference, options.presentationMode != .reference {
            detachFromBoard(id, restoringSize: false)
        }
        if !wasReference, options.presentationMode == .reference,
           let frame = session.referenceArrangementFrame {
            staggerReference(session, from: frame, excluding: id)
        }
        refreshBoardChrome()
        requestVisibilityUpdate()
        publishSnapshots()
    }

    func setReferenceScale(_ scale: Double, for id: UUID) {
        guard let session = sessionsByID[id], !session.isBoardMember else { return }
        session.resizeReference(scale: scale)
        publishSnapshots()
    }

    private func staggerReference(_ session: PinSession, from frame: CGRect, excluding id: UUID) {
        let screens = NSScreen.screens.map(\.visibleFrame)
        guard let index = FloatingControlsLayout.screenIndex(source: frame, screens: screens) else { return }
        let existing = sessionsByID.compactMap { otherID, other in
            otherID == id ? nil : other.referenceArrangementFrame
        }
        let staggered = ReferencePlacementGeometry.staggeredFrame(
            frame, existingFrames: existing, visibleFrame: screens[index])
        if staggered.origin != frame.origin {
            session.applyReferenceArrangementFrame(staggered)
        }
    }

    func beginCropSelection(_ id: UUID) {
        sessionsByID[id]?.beginCropSelection()
    }

    func setCaptureQuality(_ quality: CaptureQuality, for id: UUID) {
        sessionsByID[id]?.setCaptureQuality(quality)
    }

    func focusControls(_ id: UUID) {
        sessionsByID[id]?.focusControls()
    }

    func arrangeReferences(in corner: ReferenceArrangementCorner) {
        recordBoardHistory()
        dissolveAllBoards(restoringSize: true)
        let screens = NSScreen.screens.map(\.visibleFrame)
        var groups: [Int: [(PinSession, CGRect)]] = [:]
        for id in insertionOrder {
            guard let session = sessionsByID[id], let frame = session.referenceArrangementFrame,
                  let screen = FloatingControlsLayout.screenIndex(source: frame, screens: screens) else { continue }
            groups[screen, default: []].append((session, frame))
        }
        for (screen, references) in groups {
            let frames = ReferenceArrangementGeometry.frames(references.map { $0.1 }, in: screens[screen], corner: corner)
            for ((session, _), frame) in zip(references, frames) {
                session.applyReferenceArrangementFrame(frame)
            }
        }
        syncWorkspaceFromSessions()
        refreshBoardChrome()
    }

    func applyBoardPreset(_ preset: ReferenceBoardPreset) {
        let screens = NSScreen.screens.map(\.visibleFrame)
        var groups: [Int: [PinSession]] = [:]
        for id in insertionOrder {
            guard let session = sessionsByID[id], session.referenceArrangementFrame != nil,
                  session.isReferenceInteractive || session.snapshot.options.presentationMode == .reference,
                  let frame = session.referenceArrangementFrame,
                  let screen = FloatingControlsLayout.screenIndex(source: frame, screens: screens) else { continue }
            groups[screen, default: []].append(session)
        }
        let eligible = groups.values.contains { $0.count >= 2 }
        guard eligible else { return }
        recordBoardHistory()
        dissolveAllBoards(restoringSize: false)
        for (screen, sessions) in groups where sessions.count >= 2 {
            let tiles = sessions.compactMap { session -> ReferenceBoardTile? in
                guard let frame = session.referenceArrangementFrame else { return nil }
                return ReferenceBoardTile(id: session.id, frame: frame, aspect: session.currentReferenceAspect)
            }
            guard let board = ReferenceBoardLayout.preset(preset, tiles: tiles, in: screens[screen]) else { continue }
            var workspace = currentWorkspace()
            ReferenceBoardLayout.applying(board, to: &workspace)
            applyWorkspace(workspace)
        }
        refreshBoardChrome()
        publishSnapshots()
    }

    func undoBoardChange() {
        guard let restored = boardHistory.undo(current: currentWorkspace()) else { return }
        applyWorkspace(restored, restoringIndependence: true, restoreAspect: false)
        refreshBoardChrome()
        publishSnapshots()
    }

    func redoBoardChange() {
        guard let restored = boardHistory.redo(current: currentWorkspace()) else { return }
        applyWorkspace(restored, restoringIndependence: true, restoreAspect: false)
        refreshBoardChrome()
        publishSnapshots()
    }

    func refreshPresentationCopy() {
        for session in sessionsByID.values { session.refreshPresentationCopy() }
    }

    func snapshotFrontmostIntent() throws -> TargetIntentSnapshot {
        try resolver.snapshotIntent(excluding: overlayWindowIDs)
    }

    func snapshotShortcutIntent(at point: CGPoint) throws -> PinShortcutIntent {
        var overlayPinIDs: [CGWindowID: UUID] = [:]
        for (id, session) in sessionsByID {
            if let windowID = session.overlayWindowID { overlayPinIDs[windowID] = id }
        }
        return try resolver.snapshotShortcutIntent(at: point, overlayPinIDs: overlayPinIDs)
    }

    func toggle(_ intent: TargetIntentSnapshot) async throws {
        guard !isReplacing(with: intent.descriptor.id) else { return }
        if let sessionID = sessionIDByWindowID[intent.descriptor.id] {
            await unpin(sessionID)
            return
        }

        let requestToken: UUID
        switch pendingPinRequests.reserve(
            windowID: intent.descriptor.id,
            activeWindowIDs: Set(sessionIDByWindowID.keys),
            activeRegionCount: regionIDs.count,
            maximumCount: Self.maximumPinCount
        ) {
        case .reserved(let token):
            requestToken = token
        case .duplicate:
            return
        case .limitReached:
            throw PinCoordinatorError.pinLimitReached(maximum: Self.maximumPinCount)
        }

        let requestedGeneration = operationGeneration
        let requestedVisibilityRevision = visibilityPolicy.globalVisibilityRevision
        defer {
            pendingPinRequests.finish(windowID: intent.descriptor.id, token: requestToken)
        }

        let target = try await resolver.resolve(intent)
        guard requestedGeneration == operationGeneration else {
            throw PinCoordinatorError.operationCancelled
        }

        if let duplicateSessionID = sessionIDByWindowID[target.descriptor.id] {
            await unpin(duplicateSessionID)
            return
        }

        let session = PinSession(target: target)
        var options = session.options
        if let frameRate = frameRateForApplication?(session.snapshot.bundleIdentifier) {
            options.frameRate = frameRate
            session.setOptions(options)
        }
        // Adding a new reference is an explicit request to see the group again.
        // Application-specific rules still apply to each existing reference.
        if visibilityPolicy.revealAfterAddingPin(ifUnchangedSince: requestedVisibilityRevision) {
            onVisibilityChanged?(false)
            // Restore the existing group even if this new capture fails to start.
            // Otherwise its visible policy would disagree with retained hidden panels.
            requestVisibilityUpdate()
        }
        session.presentationModel = presentationModel
        configureCallbacks(for: session)
        sessionsByID[session.id] = session
        insertionOrder.append(session.id)
        publishSnapshots()

        do {
            if visibilityPolicy.suppresses(session.options) {
                try await session.setPresentationSuppressed(true)
            }
            try await session.startInitialCapture(with: target)
            guard requestedGeneration == operationGeneration,
                  sessionsByID[session.id] === session else {
                throw PinCoordinatorError.operationCancelled
            }
        } catch {
            guard requestedGeneration == operationGeneration, sessionsByID[session.id] === session else {
                throw PinCoordinatorError.operationCancelled
            }
            if CaptureAccess.wasDeclined(error) || !CGPreflightScreenCaptureAccess() {
                clearAllImmediately()
                throw PinCoordinatorError.screenRecordingRevoked
            }
            await removeFailedSession(session)
            throw error
        }
        updateTrackerActivity()
        publishSnapshots()
        try await reconcileVisibility()
    }

    func addRegionPin(_ selection: RegionSelection) async throws {
        guard let regionToken = pendingPinRequests.reserveRegion(
            activeWindowIDs: Set(sessionIDByWindowID.keys),
            activeRegionCount: regionIDs.count,
            maximumCount: Self.maximumPinCount
        ) else {
            throw PinCoordinatorError.pinLimitReached(maximum: Self.maximumPinCount)
        }
        defer { pendingPinRequests.finish(regionToken: regionToken) }

        let requestedGeneration = operationGeneration
        let requestedVisibilityRevision = visibilityPolicy.globalVisibilityRevision
        let target = try await resolver.resolveRegion(selection)
        guard requestedGeneration == operationGeneration else {
            throw PinCoordinatorError.operationCancelled
        }

        // A region mirror opens exactly over the selected rectangle; staggering
        // it would break the spatial link between picture and source region.
        let frame = target.appKitFrame
        let session = PinSession(regionTarget: target, initialFrame: frame)
        if visibilityPolicy.revealAfterAddingPin(ifUnchangedSince: requestedVisibilityRevision) {
            onVisibilityChanged?(false)
            requestVisibilityUpdate()
        }
        session.presentationModel = presentationModel
        configureCallbacks(for: session)
        sessionsByID[session.id] = session
        regionIDs.insert(session.id)
        // The session now occupies an active region slot. Release the pending
        // reservation in the same turn so it is never counted twice.
        pendingPinRequests.finish(regionToken: regionToken)
        insertionOrder.append(session.id)
        publishSnapshots()

        do {
            if visibilityPolicy.suppresses(session.options) {
                try await session.setPresentationSuppressed(true)
            }
            try await session.startInitialCapture(with: .region(target))
            guard requestedGeneration == operationGeneration,
                  sessionsByID[session.id] === session else {
                throw PinCoordinatorError.operationCancelled
            }
        } catch {
            guard requestedGeneration == operationGeneration, sessionsByID[session.id] === session else {
                throw PinCoordinatorError.operationCancelled
            }
            if CaptureAccess.wasDeclined(error) || !CGPreflightScreenCaptureAccess() {
                clearAllImmediately()
                throw PinCoordinatorError.screenRecordingRevoked
            }
            await removeFailedSession(session)
            throw error
        }
        updateTrackerActivity()
        publishSnapshots()
        try await reconcileVisibility()
    }

    func freeze(_ id: UUID) async throws {
        guard let session = sessionsByID[id] else {
            throw PinCoordinatorError.pinNotFound
        }
        guard pendingSessionOperations.insert(id).inserted else { return }
        defer { pendingSessionOperations.remove(id) }
        try await session.freeze(reason: .manual)
        updateTrackerActivity()
        publishSnapshots()
    }

    func replaceSource(_ id: UUID, with choice: FuwaWindowChoice) async throws {
        guard let session = sessionsByID[id], session.snapshot.canReplaceSource,
              pendingSessionOperations.insert(id).inserted else { throw PinCoordinatorError.operationCancelled }
        defer { pendingSessionOperations.remove(id) }

        do {
            // Resolve the window ID and owner PID again. Neither a matching
            // title nor an old thumbnail authorizes a substitute.
            let target = try await resolver.resolveExact(matching: choice.intent.descriptor)
            guard sessionsByID[id] === session, session.snapshot.canReplaceSource,
                  sessionIDByWindowID[choice.id] == nil, !isReplacing(with: choice.id),
                  !pendingPinRequests.contains(windowID: choice.id) else {
                throw PinCoordinatorError.operationCancelled
            }
            try await session.replaceSource(with: target)
        } catch where CaptureAccess.wasLost(error) {
            guard sessionsByID[id] === session else { throw PinCoordinatorError.operationCancelled }
            clearAllImmediately()
            throw PinCoordinatorError.screenRecordingRevoked
        }
    }

    func resume(_ id: UUID) async throws {
        guard let session = sessionsByID[id] else {
            throw PinCoordinatorError.pinNotFound
        }
        guard pendingSessionOperations.insert(id).inserted else { return }
        defer { pendingSessionOperations.remove(id) }

        do {
            if session.isRegionPin {
                guard let previous = session.regionTarget else {
                    throw PinCoordinatorError.pinNotFound
                }
                let target = try await resolver.refreshRegion(previous)
                guard sessionsByID[id] === session else {
                    throw PinCoordinatorError.operationCancelled
                }
                try await session.resume(with: .region(target))
            } else {
                let target = try await resolver.resolveExact(matching: session.descriptor)
                guard sessionsByID[id] === session else {
                    throw PinCoordinatorError.operationCancelled
                }
                try await session.resume(with: target)
            }
        } catch where CaptureAccess.wasLost(error) {
            guard sessionsByID[id] === session else { throw PinCoordinatorError.operationCancelled }
            // Resuming can be the first operation after permission was revoked
            // while every pin was frozen. Treat that detection as the same
            // global privacy boundary as an active stream ending.
            clearAllImmediately()
            throw PinCoordinatorError.screenRecordingRevoked
        } catch TargetResolutionError.intentDisappeared {
            guard sessionsByID[id] === session else {
                throw PinCoordinatorError.operationCancelled
            }
            await session.markSourceUnavailable()
            updateTrackerActivity()
            publishSnapshots()
            throw TargetResolutionError.intentDisappeared(windowID: session.sourceWindowID)
        } catch TargetResolutionError.regionDisplayUnavailable(let displayID) {
            guard sessionsByID[id] === session else {
                throw PinCoordinatorError.operationCancelled
            }
            await session.markSourceUnavailable()
            updateTrackerActivity()
            publishSnapshots()
            throw TargetResolutionError.regionDisplayUnavailable(displayID: displayID)
        }
        updateTrackerActivity()
        publishSnapshots()
    }

    func unpin(_ id: UUID) async {
        guard let session = sessionsByID.removeValue(forKey: id) else { return }
        pendingSessionOperations.remove(id)
        regionIDs.remove(id)
        insertionOrder.removeAll(where: { $0 == id })
        detachFromBoard(id, restoringSize: false)
        resetVisibilityIfEmpty()
        session.onChange = nil
        session.onGeometryChanged = nil
        session.onFailure = nil
        session.onScreenRecordingRevoked = nil
        session.onOptionsChanged = nil
        session.onReferenceDragBegan = nil
        session.onReferenceDragMoved = nil
        session.onReferenceDragEnded = nil
        session.onBoardResizeHit = nil
        session.onBoardEqualizeHit = nil
        session.onBoardResizeBegan = nil
        session.onBoardResizeMoved = nil
        session.onBoardResizeEnded = nil
        session.boardResizeCursor = nil
        session.prepareForStop()
        updateTrackerActivity()
        publishSnapshots()
        await session.stop()
    }

    func clearAll() async {
        let sessions = prepareToClearAll()
        await finishStopping(sessions)
    }

    /// Used for lock, sleep, user switch, permission revocation and termination.
    /// The sensitive work completes synchronously; stream shutdown continues in
    /// a detached main-actor task after every panel and pixel has disappeared.
    func clearAllImmediately() {
        let sessions = prepareToClearAll()
        Task { @MainActor in
            await finishStopping(sessions)
        }
    }

    private func prepareToClearAll() -> [PinSession] {
        operationGeneration &+= 1
        visibilityReconciler.invalidate()
        let sessions = insertionOrder.compactMap { sessionsByID[$0] }
        sessionsByID.removeAll()
        regionIDs.removeAll()
        insertionOrder.removeAll()
        pendingPinRequests.clear()
        pendingSessionOperations.removeAll()
        boardWorkspace = ReferenceBoardWorkspace()
        boardHistory.removeAll()
        boardDrag = nil
        boardChrome.removeAll()
        visibilityPolicy.arePinsTemporarilyHidden = false
        setPinsHidden(false)
        tracker.stop()

        for session in sessions {
            session.onChange = nil
            session.onGeometryChanged = nil
            session.onFailure = nil
            session.onScreenRecordingRevoked = nil
            session.onOptionsChanged = nil
            session.onReferenceDragBegan = nil
            session.onReferenceDragMoved = nil
            session.onReferenceDragEnded = nil
            session.onBoardResizeHit = nil
            session.onBoardEqualizeHit = nil
            session.onBoardResizeBegan = nil
            session.onBoardResizeMoved = nil
            session.onBoardResizeEnded = nil
            session.boardResizeCursor = nil
            session.prepareForStop()
        }
        publishSnapshots()

        return sessions
    }

    private func finishStopping(_ sessions: [PinSession]) async {
        for session in sessions {
            await session.stop()
        }
    }

    private var overlayWindowIDs: Set<CGWindowID> {
        Set(sessionsByID.values.compactMap { $0.overlayWindowID })
    }

    private func configureCallbacks(for session: PinSession) {
        var previousFrameRate = session.options.frameRate
        session.onOptionsChanged = { [weak self, weak session] options in
            guard let self, let session, self.sessionsByID[session.id] === session else { return }
            if options.frameRate != previousFrameRate {
                previousFrameRate = options.frameRate
                self.onOptionsChanged?(session.snapshot)
            }
            self.prepareRequiredSuppression()
            self.requestVisibilityUpdate()
        }
        session.onChange = { [weak self, weak session] in
            guard let self, let session, self.sessionsByID[session.id] === session else {
                return
            }
            self.updateTrackerActivity()
            self.publishSnapshots()
        }
        session.onReferenceDragBegan = { [weak self, weak session] in
            guard let self, let session else { return }
            self.beginBoardDrag(session)
        }
        session.onReferenceDragMoved = { [weak self, weak session] in
            guard let self, let session else { return }
            self.updateBoardDrag(session)
        }
        session.onReferenceDragEnded = { [weak self, weak session] in
            guard let self, let session else { return }
            self.endBoardDrag(session)
        }
        session.onBoardResizeHit = { [weak self] point in
            self?.boardPointerHit(at: point) != nil
        }
        session.onBoardEqualizeHit = { [weak self] point in
            self?.equalizeBoard(at: point) ?? false
        }
        session.onBoardResizeBegan = { [weak self] in
            self?.beginBoardPointerResize()
        }
        session.onBoardResizeMoved = { [weak self] point in
            self?.updateBoardPointerResize(to: point)
        }
        session.onBoardResizeEnded = { [weak self] in
            self?.endBoardPointerResize()
        }
        session.boardResizeCursor = { [weak self] point in
            self?.boardResizeCursor(at: point)
        }
        session.onGeometryChanged = { [weak self] in
            self?.tracker.markGeometryChanged()
        }
        session.onFailure = { [weak self] error in
            self?.onFailure?(error)
        }
        session.onScreenRecordingRevoked = { [weak self] in
            guard let self else { return }
            self.clearAllImmediately()
            self.onFailure?(PinCoordinatorError.screenRecordingRevoked)
        }
    }

    private func reconcileSessions(with inventory: WindowTrackingSnapshot) {
        for session in sessionsByID.values where session.needsWindowTracking {
            session.reconcile(
                descriptor: inventory.descriptor(for: session.sourceWindowID),
                coordinateSpace: inventory.coordinateSpace
            )
        }
        updateTrackerActivity()
    }

    private func updateTrackerActivity() {
        if sessionsByID.values.contains(where: { $0.needsWindowTracking }) {
            tracker.start()
        } else {
            tracker.stop()
        }
    }

    private func removeFailedSession(_ session: PinSession) async {
        guard sessionsByID[session.id] === session else { return }
        sessionsByID.removeValue(forKey: session.id)
        regionIDs.remove(session.id)
        insertionOrder.removeAll(where: { $0 == session.id })
        detachFromBoard(session.id, restoringSize: false)
        resetVisibilityIfEmpty()
        session.onChange = nil
        session.onGeometryChanged = nil
        session.onFailure = nil
        session.onScreenRecordingRevoked = nil
        session.onOptionsChanged = nil
        session.onReferenceDragBegan = nil
        session.onReferenceDragMoved = nil
        session.onReferenceDragEnded = nil
        session.onBoardResizeHit = nil
        session.onBoardEqualizeHit = nil
        session.onBoardResizeBegan = nil
        session.onBoardResizeMoved = nil
        session.onBoardResizeEnded = nil
        session.boardResizeCursor = nil
        session.prepareForStop()
        updateTrackerActivity()
        publishSnapshots()
        await session.stop()
    }

    private func publishSnapshots() {
        onPinsChanged?(snapshots)
    }

    private func resetVisibilityIfEmpty() {
        guard sessionsByID.isEmpty else { return }
        visibilityPolicy.arePinsTemporarilyHidden = false
        setPinsHidden(false)
    }

    private func setPinsHidden(_ hidden: Bool) {
        guard arePinsHidden != hidden else { return }
        visibilityPolicy.arePinsHidden = hidden
        if hidden { prepareRequiredSuppression() }
        refreshBoardChrome()
        onVisibilityChanged?(hidden)
    }

    private func prepareRequiredSuppression() {
        for id in insertionOrder {
            guard let session = sessionsByID[id],
                  visibilityPolicy.suppresses(session.options),
                  !session.snapshot.isHidden else { continue }
            session.preparePresentationSuppression()
        }
    }

    private func requestVisibilityUpdate() {
        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await self.reconcileVisibility()
            } catch is CancellationError {
                // Clearing pins intentionally invalidates pending visibility work.
            } catch {
                self.onFailure?(error)
            }
        }
    }

    private func reconcileVisibility() async throws {
        try await visibilityReconciler.reconcile { [weak self] in
            guard let self else { throw CancellationError() }
            let requestedGeneration = self.operationGeneration
            var firstError: Error?
            // Conceal every affected panel before awaiting any stream shutdown.
            // A slow first stream must not leave the remaining references visible.
            self.prepareRequiredSuppression()
            for id in self.insertionOrder {
                try Task.checkCancellation()
                guard requestedGeneration == self.operationGeneration else {
                    throw CancellationError()
                }
                guard let session = self.sessionsByID[id] else { continue }
                let suppressed = self.visibilityPolicy.suppresses(session.options)
                if suppressed || session.snapshot.isHidden != suppressed {
                    do {
                        try await session.setPresentationSuppressed(suppressed)
                    } catch {
                        guard requestedGeneration == self.operationGeneration else {
                            throw CancellationError()
                        }
                        if self.sessionsByID[id] === session, firstError == nil {
                            firstError = error
                        }
                    }
                }
            }
            self.updateTrackerActivity()
            self.publishSnapshots()
            self.refreshBoardChrome()
            if let firstError { throw firstError }
        }
    }

    private func configureBoardChrome() {
        boardChrome.onResizeBegan = { [weak self] _ in
            self?.setBoardChromeInteraction(true)
            self?.recordBoardHistory()
        }
        boardChrome.onResizeGutter = { [weak self] boardID, path, point in
            self?.resizeBoardGutter(boardID, path: path, to: point)
        }
        boardChrome.onResizeIntersection = { [weak self] boardID, intersection, point in
            self?.resizeBoardIntersection(boardID, intersection: intersection, to: point)
        }
        boardChrome.onEqualizeGutter = { [weak self] boardID, path in
            self?.equalizeBoardGutter(boardID, path: path)
        }
        boardChrome.onEqualizeIntersection = { [weak self] boardID, intersection in
            self?.equalizeBoardIntersection(boardID, intersection: intersection)
        }
        boardChrome.onResizeEnded = { [weak self] _ in
            self?.setBoardChromeInteraction(false)
            self?.refreshBoardChrome()
            self?.publishSnapshots()
        }
    }

    private func handleBoardUndoKey(flags: NSEvent.ModifierFlags, characters: String?) -> Bool {
        guard flags.contains(.command), characters?.lowercased() == "z" else { return false }
        if NSApp.keyWindow?.firstResponder is NSTextView { return false }
        if flags.contains(.shift) {
            guard canRedoBoardChange else { return false }
            redoBoardChange()
            return true
        }
        guard canUndoBoardChange else { return false }
        undoBoardChange()
        return true
    }

    private func beginBoardDrag(_ session: PinSession) {
        guard session.options.presentationMode == .reference,
              session.referenceArrangementFrame != nil else { return }
        syncWorkspaceFromSessions()
        boardDrag = ReferenceBoardDragSession(
            pinID: session.id,
            startPointer: NSEvent.mouseLocation,
            startWorkspace: currentWorkspace()
        )
        setBoardChromeInteraction(true)
        boardChrome.hidePreview()
    }

    private func updateBoardDrag(_ session: PinSession) {
        guard var drag = boardDrag, drag.pinID == session.id,
              let frame = session.referenceArrangementFrame else { return }
        let pointer = NSEvent.mouseLocation
        let translation = CGSize(width: pointer.x - drag.startPointer.x, height: pointer.y - drag.startPointer.y)
        let visible = visibleFrame(for: frame)

        if let board = drag.startWorkspace.board(containing: session.id), !drag.detached {
            let tearsOff = NSEvent.modifierFlags.intersection(.deviceIndependentFlagsMask).contains(.option)
            if tearsOff {
                applyWorkspace(drag.startWorkspace)
                session.applyReferenceArrangementFrame(frame)
                drag.tearOffAttempt = true
                if ReferenceBoardDetach.shouldDetach(
                    draggedFrame: frame, boardBounds: board.bounds, translation: translation, tearsOff: true
                ) {
                    detachDraggedTile(session, frame: frame, visible: visible, drag: &drag)
                } else {
                    boardDrag = drag
                    refreshBoardChrome()
                    return
                }
            } else {
                let moved = ReferenceBoardMove.moving(
                    boardID: board.id, by: translation, workspace: drag.startWorkspace, visibleFrame: visible
                )
                applyWorkspace(moved)
                if let movedBoard = moved.board(containing: session.id),
                   ReferenceBoardDetach.shouldDetachAfterClamp(
                    pointer: pointer, movedBoardBounds: movedBoard.bounds, translation: translation
                   ) {
                    session.applyReferenceArrangementFrame(frame)
                    detachDraggedTile(session, frame: frame, visible: visible, drag: &drag)
                } else {
                    boardDrag = drag
                    refreshBoardChrome()
                    return
                }
            }
        }

        boardDrag = drag
        var workspace = currentWorkspace()
        workspace.frames[session.id] = frame
        if let proposal = ReferenceBoardSnap.proposal(
            draggedID: session.id, draggedFrame: frame, workspace: workspace, visibleFrame: visible
        ) {
            let reduceMotion = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
            let preview = proposal.board.tileIDs.compactMap { proposal.previewFrames[$0] }
            boardChrome.showPreview(frames: preview, reduceMotion: reduceMotion)
        } else {
            boardChrome.hidePreview()
        }
        refreshBoardChrome()
    }

    private func endBoardDrag(_ session: PinSession) {
        defer {
            boardDrag = nil
            boardChrome.hidePreview()
            setBoardChromeInteraction(false)
            refreshBoardChrome()
            publishSnapshots()
        }
        guard let drag = boardDrag, drag.pinID == session.id,
              let frame = session.referenceArrangementFrame else { return }
        let visible = visibleFrame(for: frame)
        var workspace = currentWorkspace()
        workspace.frames[session.id] = frame

        if drag.startWorkspace.board(containing: session.id) != nil, !drag.detached {
            if drag.tearOffAttempt {
                applyWorkspace(drag.startWorkspace)
                return
            }
            if workspace != drag.startWorkspace {
                if !drag.recordedHistory { recordBoardHistory(drag.startWorkspace) }
            }
            return
        }

        if let proposal = ReferenceBoardSnap.proposal(
            draggedID: session.id, draggedFrame: frame, workspace: workspace, visibleFrame: visible
        ) {
            if !drag.recordedHistory { recordBoardHistory(drag.startWorkspace) }
            applyWorkspace(ReferenceBoardSnap.commit(proposal, workspace: workspace, visibleFrame: visible))
            return
        }

        if drag.detached { return }
        syncWorkspaceFromSessions()
    }

    private func resizeBoardGutter(_ boardID: UUID, path: ReferenceBoardSplitPath, to point: CGPoint) {
        guard let board = boardWorkspace.boards.first(where: { $0.id == boardID }) else { return }
        var workspace = currentWorkspace()
        let resized = ReferenceBoardResize.resizing(board: board, gutter: path, to: point)
        ReferenceBoardLayout.applying(resized, to: &workspace)
        applyWorkspace(workspace)
        refreshBoardChrome()
    }

    private func resizeBoardIntersection(
        _ boardID: UUID,
        intersection: ReferenceBoardIntersection,
        to point: CGPoint
    ) {
        guard let board = boardWorkspace.boards.first(where: { $0.id == boardID }) else { return }
        var workspace = currentWorkspace()
        let resized = ReferenceBoardResize.resizing(board: board, intersection: intersection, to: point)
        ReferenceBoardLayout.applying(resized, to: &workspace)
        applyWorkspace(workspace)
        refreshBoardChrome()
    }

    private func equalizeBoardGutter(_ boardID: UUID, path: ReferenceBoardSplitPath) {
        guard let board = boardWorkspace.boards.first(where: { $0.id == boardID }) else { return }
        recordBoardHistory()
        var workspace = currentWorkspace()
        let equalized = ReferenceBoardResize.equalizing(board: board, gutter: path)
        ReferenceBoardLayout.applying(equalized, to: &workspace)
        applyWorkspace(workspace)
        refreshBoardChrome()
        publishSnapshots()
    }

    private func equalizeBoardIntersection(_ boardID: UUID, intersection: ReferenceBoardIntersection) {
        guard let board = boardWorkspace.boards.first(where: { $0.id == boardID }) else { return }
        recordBoardHistory()
        var workspace = currentWorkspace()
        let equalized = ReferenceBoardResize.equalizing(board: board, intersection: intersection)
        ReferenceBoardLayout.applying(equalized, to: &workspace)
        applyWorkspace(workspace)
        refreshBoardChrome()
        publishSnapshots()
    }

    private func detachDraggedTile(
        _ session: PinSession,
        frame: CGRect,
        visible: CGRect,
        drag: inout ReferenceBoardDragSession
    ) {
        if !drag.recordedHistory {
            recordBoardHistory(drag.startWorkspace)
            drag.recordedHistory = true
        }
        drag.detached = true
        boardDrag = drag
        let detached = ReferenceBoardDetach.detaching(
            session.id, from: drag.startWorkspace, detachedFrame: frame, visibleFrame: visible
        )
        applyWorkspace(detached, restoringIndependence: true, restoreAspect: true)
        session.applyReferenceArrangementFrame(frame)
    }

    private func boardPointerHit(at point: CGPoint) -> ReferenceBoardPointerHit? {
        for board in boardWorkspace.boards {
            if let hit = ReferenceBoardResize.hit(at: point, board: board) {
                return hit
            }
        }
        return nil
    }

    private func boardResizeCursor(at point: CGPoint) -> NSCursor? {
        switch boardPointerHit(at: point) {
        case .intersection:
            return .crosshair
        case .gutter(let gutter):
            return gutter.axis == .horizontal ? .resizeLeftRight : .resizeUpDown
        case nil:
            return nil
        }
    }

    private func equalizeBoard(at point: CGPoint) -> Bool {
        switch boardPointerHit(at: point) {
        case .intersection(let intersection):
            equalizeBoardIntersection(intersection.boardID, intersection: intersection)
            return true
        case .gutter(let gutter):
            equalizeBoardGutter(gutter.boardID, path: gutter.path)
            return true
        case nil:
            return false
        }
    }

    private func beginBoardPointerResize() {
        guard let hit = boardPointerHit(at: NSEvent.mouseLocation) else { return }
        boardPointerResize = hit
        setBoardChromeInteraction(true)
        recordBoardHistory()
    }

    private func updateBoardPointerResize(to point: CGPoint) {
        switch boardPointerResize {
        case .intersection(let intersection):
            resizeBoardIntersection(intersection.boardID, intersection: intersection, to: point)
        case .gutter(let gutter):
            resizeBoardGutter(gutter.boardID, path: gutter.path, to: point)
        case nil:
            break
        }
    }

    private func endBoardPointerResize() {
        boardPointerResize = nil
        setBoardChromeInteraction(false)
        refreshBoardChrome()
        publishSnapshots()
    }

    private func setBoardChromeInteraction(_ active: Bool) {
        for session in sessionsByID.values {
            session.setBoardInteractionActive(active)
        }
    }

    private func detachFromBoard(_ id: UUID, restoringSize: Bool) {
        guard boardWorkspace.board(containing: id) != nil else {
            sessionsByID[id]?.setBoardMember(false)
            return
        }
        recordBoardHistory()
        let frame = sessionsByID[id]?.referenceArrangementFrame ?? boardWorkspace.frames[id] ?? .zero
        let visible = visibleFrame(for: frame)
        let next = ReferenceBoardDetach.detaching(id, from: currentWorkspace(), detachedFrame: frame, visibleFrame: visible)
        applyWorkspace(next, restoringIndependence: restoringSize, restoreAspect: restoringSize)
        refreshBoardChrome()
    }

    private func dissolveAllBoards(restoringSize: Bool) {
        for session in sessionsByID.values where session.isBoardMember {
            if restoringSize {
                session.restoreIndependentReferenceSize()
            } else {
                session.setBoardMember(false)
            }
        }
        boardWorkspace.boards.removeAll()
        syncWorkspaceFromSessions()
    }

    private func reclampBoardsToDisplays() {
        var workspace = currentWorkspace()
        for board in workspace.boards {
            let visible = visibleFrame(for: board.bounds)
            ReferenceBoardLayout.applying(ReferenceBoardLayout.fitted(board, in: visible), to: &workspace)
        }
        applyWorkspace(workspace)
        refreshBoardChrome()
    }

    private func recordBoardHistory(_ snapshot: ReferenceBoardWorkspace? = nil) {
        boardHistory.record(snapshot ?? currentWorkspace())
    }

    private func currentWorkspace() -> ReferenceBoardWorkspace {
        syncWorkspaceFromSessions()
        return boardWorkspace
    }

    private func syncWorkspaceFromSessions() {
        var frames: [UUID: CGRect] = [:]
        var aspects: [UUID: CGSize] = [:]
        for session in sessionsByID.values {
            guard let frame = session.referenceArrangementFrame else { continue }
            frames[session.id] = frame
            aspects[session.id] = session.currentReferenceAspect
        }
        boardWorkspace.frames = frames
        boardWorkspace.aspects = aspects
        boardWorkspace.boards.removeAll { board in
            board.tileIDs.contains { sessionsByID[$0] == nil }
        }
    }

    private func applyWorkspace(
        _ workspace: ReferenceBoardWorkspace,
        restoringIndependence: Bool = false,
        restoreAspect: Bool = false
    ) {
        boardWorkspace = workspace
        let grouped = Set(workspace.boards.flatMap(\.tileIDs))
        for session in sessionsByID.values {
            if grouped.contains(session.id), let frame = workspace.frames[session.id] {
                session.applyBoardFrame(frame)
            } else if session.isBoardMember || restoringIndependence {
                if let frame = workspace.frames[session.id] {
                    session.applyReferenceArrangementFrame(frame)
                }
                if restoreAspect {
                    session.restoreIndependentReferenceSize()
                } else {
                    session.setBoardMember(false)
                }
            } else if let frame = workspace.frames[session.id],
                      session.referenceArrangementFrame != frame {
                session.applyReferenceArrangementFrame(frame)
            }
        }
    }

    private func refreshBoardChrome() {
        let hidden = visibilityPolicy.arePinsHidden || visibilityPolicy.arePinsTemporarilyHidden
        let boards = boardWorkspace.boards.filter { board in
            board.tileIDs.allSatisfy { sessionsByID[$0]?.snapshot.isHidden != true }
        }
        let visibleBoards = hidden ? [] : boards
        let level = boardChromeLevel(for: visibleBoards)
        boardChrome.sync(boards: visibleBoards, visible: !hidden && !visibleBoards.isEmpty, level: level)
        if hidden { boardChrome.hidePreview() }
        // Keep reference tiles above the gutter overlay so ordinary clicks,
        // hover controls and double-clicks still reach the pictures.
        for board in visibleBoards {
            for id in board.tileIDs {
                sessionsByID[id]?.orderReferenceFront()
            }
        }
    }

    private func boardChromeLevel(for boards: [ReferenceBoard]) -> NSWindow.Level {
        let ids = Set(boards.flatMap(\.tileIDs))
        let usesFloatingLevel = sessionsByID.contains(where: { id, session in
            ids.contains(id) && session.referenceWindowLevel == .floating
        })
        return usesFloatingLevel ? .floating : .normal
    }

    private func visibleFrame(for frame: CGRect) -> CGRect {
        let screens = NSScreen.screens
        let visibles = screens.map(\.visibleFrame)
        guard let index = FloatingControlsLayout.screenIndex(source: frame, screens: screens.map(\.frame)) else {
            return NSScreen.main?.visibleFrame ?? frame
        }
        return visibles[index]
    }
}

private struct ReferenceBoardDragSession {
    var pinID: UUID
    var startPointer: CGPoint
    var startWorkspace: ReferenceBoardWorkspace
    var detached = false
    var recordedHistory = false
    var tearOffAttempt = false
}
