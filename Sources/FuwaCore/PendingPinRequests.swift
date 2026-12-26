import CoreGraphics
import Foundation

/// Reservations survive suspension while a window or screen region is being
/// resolved or started. A token scopes cleanup to its own request, even after
/// clear-all and re-pin. Window and region pins share one capacity limit.
public struct PendingPinRequests {
    public enum Admission: Equatable {
        case reserved(UUID)
        case duplicate
        case limitReached
    }

    private var windowRequests: [CGWindowID: UUID] = [:]
    private var regionRequests: Set<UUID> = []

    public init() {}

    /// A replacement can reuse an occupied slot, but must not take a window
    /// already being resolved by an ordinary pin request.
    public func contains(windowID: CGWindowID) -> Bool {
        windowRequests[windowID] != nil
    }

    private func occupiedSlots(
        activeWindowIDs: Set<CGWindowID>,
        activeRegionCount: Int
    ) -> Int {
        // A starting window session is already in activeWindowIDs, but its
        // request remains pending until startCapture returns. Count that
        // window once, and count region sessions plus pending region requests
        // alongside the window reservations.
        activeWindowIDs.union(windowRequests.keys).count
            + max(0, activeRegionCount)
            + regionRequests.count
    }

    public mutating func reserve(
        windowID: CGWindowID,
        activeWindowIDs: Set<CGWindowID>,
        activeRegionCount: Int = 0,
        maximumCount: Int
    ) -> Admission {
        guard windowRequests[windowID] == nil else { return .duplicate }
        guard occupiedSlots(
            activeWindowIDs: activeWindowIDs,
            activeRegionCount: activeRegionCount
        ) < maximumCount else {
            return .limitReached
        }
        let token = UUID()
        windowRequests[windowID] = token
        return .reserved(token)
    }

    /// Reserves one region-pin slot. Returns nil when the shared pin limit is full.
    public mutating func reserveRegion(
        activeWindowIDs: Set<CGWindowID>,
        activeRegionCount: Int,
        maximumCount: Int
    ) -> UUID? {
        guard occupiedSlots(
            activeWindowIDs: activeWindowIDs,
            activeRegionCount: activeRegionCount
        ) < maximumCount else {
            return nil
        }
        let token = UUID()
        regionRequests.insert(token)
        return token
    }

    public mutating func finish(windowID: CGWindowID, token: UUID) {
        guard windowRequests[windowID] == token else { return }
        windowRequests.removeValue(forKey: windowID)
    }

    public mutating func finish(regionToken: UUID) {
        regionRequests.remove(regionToken)
    }

    public mutating func clear() {
        windowRequests.removeAll()
        regionRequests.removeAll()
    }
}
