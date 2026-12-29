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
        displayObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self else { return }
                for session in self.sessionsByID.values {
                    session.reconcileDisplayArrangement()
                }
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
    }

    isolated deinit {
        if let displayObserver { NotificationCenter.default.removeObserver(displayObserver) }
        if let applicationObserver {
            NSWorkspace.shared.notificationCenter.removeObserver(applicationObserver)
        }
        visibilityReconciler.invalidate()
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
        requestVisibilityUpdate()
    }

    func setOptions(_ options: PinOptions, for id: UUID) {
        guard let session = sessionsByID[id] else { return }
        let wasReference = session.options.presentationMode == .reference
        session.setOptions(options)
        if !wasReference, options.presentationMode == .reference,
           let frame = session.referenceArrangementFrame {
            staggerReference(session, from: frame, excluding: id)
        }
        requestVisibilityUpdate()
        publishSnapshots()
    }

    func setReferenceScale(_ scale: Double, for id: UUID) {
        guard let session = sessionsByID[id] else { return }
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
        resetVisibilityIfEmpty()
        session.onChange = nil
        session.onGeometryChanged = nil
        session.onFailure = nil
        session.onScreenRecordingRevoked = nil
        session.onOptionsChanged = nil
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
        visibilityPolicy.arePinsTemporarilyHidden = false
        setPinsHidden(false)
        tracker.stop()

        for session in sessions {
            session.onChange = nil
            session.onGeometryChanged = nil
            session.onFailure = nil
            session.onScreenRecordingRevoked = nil
            session.onOptionsChanged = nil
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
        resetVisibilityIfEmpty()
        session.onChange = nil
        session.onGeometryChanged = nil
        session.onFailure = nil
        session.onScreenRecordingRevoked = nil
        session.onOptionsChanged = nil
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
            if let firstError { throw firstError }
        }
    }
}
