import CoreGraphics
import Foundation
import FuwaCore
import ScreenCaptureKit

/// A negative preflight before a first pin can lead to an authorization
/// request. A refusal from a capture already in progress must never do so.
enum CaptureAccess {
    static func wasDeclined(_ error: Error) -> Bool {
        if case PinCoordinatorError.screenRecordingRevoked = error { return true }
        return (error as? SCStreamError)?.code == .userDeclined
    }

    static func wasLost(_ error: Error) -> Bool {
        if case TargetResolutionError.screenRecordingPermissionDenied = error { return true }
        return wasDeclined(error)
    }
}

enum PinShortcutIntent: Sendable {
    case unpin(UUID)
    case toggle(TargetIntentSnapshot)
}

struct TargetIntentSnapshot: Sendable {
    let descriptor: WindowDescriptor
    let coordinateSpace: DisplayCoordinateSpace
}

struct ResolvedTarget {
    let window: SCWindow
    let descriptor: WindowDescriptor
    let coordinateSpace: DisplayCoordinateSpace
}

enum TargetResolutionError: Error, Equatable, Sendable {
    case inventoryUnavailable(WindowInventoryError)
    case noEligibleIntent
    case screenRecordingPermissionDenied
    case shareableContentUnavailable(message: String)
    case intentDisappeared(windowID: CGWindowID)
    case intentNotShareable(windowID: CGWindowID)
    case regionDisplayUnavailable(displayID: CGDirectDisplayID)
    case regionSelectionInvalid
}

extension TargetResolutionError: LocalizedError {
    var errorDescription: String? {
        switch self {
        case .inventoryUnavailable(let error):
            error.localizedDescription
        case .noEligibleIntent:
            "No eligible front window is visible."
        case .screenRecordingPermissionDenied:
            "Screen Recording permission is required to pin this window."
        case .shareableContentUnavailable(let message):
            "The capturable window list is unavailable: \(message)"
        case .intentDisappeared:
            "The front window closed before Fuwa could start capturing it."
        case .intentNotShareable:
            "The front window is visible but macOS does not allow it to be captured."
        case .regionDisplayUnavailable:
            "The selected display is no longer available."
        case .regionSelectionInvalid:
            "The selected region is too small to capture."
        }
    }
}

/// Resolves the user's visual intent in two deliberately separate stages.
///
/// `snapshotIntent` must be called synchronously by the hotkey handler. Only
/// after that immutable intent exists should the caller start an async task and
/// call `resolve`, which confirms the exact WindowServer ID in
/// ScreenCaptureKit. An unavailable intent is always an error; the resolver
/// never selects a window behind it.
@MainActor
final class TargetResolver {
    func snapshotIntent(
        excluding overlayWindowIDs: Set<CGWindowID> = []
    ) throws -> TargetIntentSnapshot {
        try snapshotIntent(in: captureInventory(), excluding: overlayWindowIDs)
    }

    func snapshotShortcutIntent(
        at appKitPoint: CGPoint,
        overlayPinIDs: [CGWindowID: UUID]
    ) throws -> PinShortcutIntent {
        let inventory = try captureInventory()
        let point = inventory.coordinateSpace.quartzFrame(
            fromAppKitFrame: CGRect(origin: appKitPoint, size: .zero)
        ).origin
        if let id = PinShortcutTargetPolicy.pinnedPicture(
            in: inventory.orderedWindows, at: point, overlayPinIDs: overlayPinIDs,
            frontmostProcessID: inventory.frontmostProcessID
        ) {
            return .unpin(id)
        }
        return .toggle(try snapshotIntent(in: inventory, excluding: Set(overlayPinIDs.keys)))
    }

    private func snapshotIntent(
        in inventory: WindowInventory,
        excluding overlayWindowIDs: Set<CGWindowID>
    ) throws -> TargetIntentSnapshot {
        let context = SelectionContext(
            selfProcessID: ProcessInfo.processInfo.processIdentifier,
            frontmostProcessID: inventory.frontmostProcessID,
            displayBounds: inventory.activeDisplayBounds,
            excludedWindowIDs: overlayWindowIDs
        )
        guard let descriptor = SelectionPolicy.intentWindow(
            in: inventory.orderedWindows,
            context: context
        ) else {
            throw TargetResolutionError.noEligibleIntent
        }

        return TargetIntentSnapshot(
            descriptor: descriptor,
            coordinateSpace: inventory.coordinateSpace
        )
    }

    /// Refreshes an existing source by its original identity. This is the
    /// Resume path for a frozen pin: it refreshes bounds and display topology,
    /// but never applies frontmost-window selection or substitutes another ID.
    func snapshotExactWindow(
        matching previousDescriptor: WindowDescriptor
    ) throws -> TargetIntentSnapshot {
        let inventory = try captureInventory()
        guard let currentDescriptor = inventory.descriptor(
            for: previousDescriptor.id,
            ownerPID: previousDescriptor.ownerPID
        ) else {
            throw TargetResolutionError.intentDisappeared(
                windowID: previousDescriptor.id
            )
        }

        return TargetIntentSnapshot(
            descriptor: currentDescriptor,
            coordinateSpace: inventory.coordinateSpace
        )
    }

    func resolveExact(
        matching previousDescriptor: WindowDescriptor
    ) async throws -> ResolvedTarget {
        let intent = try snapshotExactWindow(matching: previousDescriptor)
        return try await resolve(intent)
    }

    /// Confirms a drag selection against the live display topology and builds a
    /// display filter that excludes every Fuwa-owned window, so a region pin can
    /// never capture the overlay, another pin, or the management window.
    func resolveRegion(_ selection: RegionSelection) async throws -> RegionTarget {
        guard let sourceRect = RegionCaptureGeometry.sourceRect(
            selection: selection.appKitRect,
            displayAppKitBounds: selection.displayAppKitBounds
        ) else {
            throw TargetResolutionError.regionSelectionInvalid
        }
        let region = DisplayCaptureRegion(displayID: selection.displayID, rect: sourceRect)
        return try await resolveRegion(region)
    }

    /// Refreshes an existing region pin after freeze/resume or display changes.
    /// The captured rectangle is preserved exactly; only the display binding,
    /// exclusion list, and global placement are re-derived.
    func refreshRegion(_ previous: RegionTarget) async throws -> RegionTarget {
        try await resolveRegion(previous.region)
    }

    private func resolveRegion(_ region: DisplayCaptureRegion) async throws -> RegionTarget {
        guard CGPreflightScreenCaptureAccess() else {
            throw TargetResolutionError.screenRecordingPermissionDenied
        }
        let inventory = try captureInventory()
        let displayQuartzBounds = CGDisplayBounds(region.displayID)
        guard WindowInventory.isDisplayActive(region.displayID),
              inventory.coordinateSpace.activeDisplayBounds.contains(displayQuartzBounds) else {
            throw TargetResolutionError.regionDisplayUnavailable(displayID: region.displayID)
        }

        let content: SCShareableContent
        do {
            content = try await SCShareableContent.excludingDesktopWindows(
                false,
                onScreenWindowsOnly: false
            )
        } catch {
            if CaptureAccess.wasDeclined(error) || !CGPreflightScreenCaptureAccess() {
                throw PinCoordinatorError.screenRecordingRevoked
            }
            throw TargetResolutionError.shareableContentUnavailable(
                message: error.localizedDescription
            )
        }
        guard let display = content.displays.first(where: { $0.displayID == region.displayID }) else {
            throw TargetResolutionError.regionDisplayUnavailable(displayID: region.displayID)
        }

        let ownPID = ProcessInfo.processInfo.processIdentifier
        let excludedWindows = content.windows.filter {
            $0.owningApplication?.processID == ownPID
        }
        let quartzBounds = RegionCaptureGeometry.quartzBounds(
            region: region,
            displayQuartzBounds: displayQuartzBounds
        )
        let displayNumber = (inventory.coordinateSpace.activeDisplayBounds
            .firstIndex(of: displayQuartzBounds) ?? 0) + 1
        return RegionTarget(
            display: display,
            region: region,
            descriptor: WindowDescriptor(
                id: 0,
                ownerPID: ownPID,
                bounds: quartzBounds
            ),
            coordinateSpace: inventory.coordinateSpace,
            appKitFrame: inventory.coordinateSpace.appKitFrame(fromQuartzFrame: quartzBounds),
            excludedWindows: excludedWindows,
            displayNumber: displayNumber
        )
    }

    func resolve(_ intent: TargetIntentSnapshot) async throws -> ResolvedTarget {
        guard CGPreflightScreenCaptureAccess() else {
            throw TargetResolutionError.screenRecordingPermissionDenied
        }

        let content: SCShareableContent
        do {
            content = try await SCShareableContent.excludingDesktopWindows(
                false,
                onScreenWindowsOnly: false
            )
        } catch {
            if CaptureAccess.wasDeclined(error) || !CGPreflightScreenCaptureAccess() {
                throw PinCoordinatorError.screenRecordingRevoked
            }
            throw TargetResolutionError.shareableContentUnavailable(
                message: error.localizedDescription
            )
        }

        let window = SelectionPolicy.confirm(
            intent.descriptor,
            among: content.windows,
            windowID: \SCWindow.windowID
        )
        guard let window else {
            guard WindowInventory.currentDescriptor(
                for: intent.descriptor.id,
                ownerPID: intent.descriptor.ownerPID
            ) != nil else {
                throw TargetResolutionError.intentDisappeared(
                    windowID: intent.descriptor.id
                )
            }
            throw TargetResolutionError.intentNotShareable(
                windowID: intent.descriptor.id
            )
        }
        guard WindowInventory.currentDescriptor(
            for: intent.descriptor.id,
            ownerPID: intent.descriptor.ownerPID
        ) != nil else {
            throw TargetResolutionError.intentDisappeared(
                windowID: intent.descriptor.id
            )
        }

        return ResolvedTarget(
            window: window,
            descriptor: intent.descriptor,
            coordinateSpace: intent.coordinateSpace
        )
    }

    private func captureInventory() throws -> WindowInventory {
        do {
            return try WindowInventory.capture()
        } catch let error as WindowInventoryError {
            throw TargetResolutionError.inventoryUnavailable(error)
        }
    }
}
