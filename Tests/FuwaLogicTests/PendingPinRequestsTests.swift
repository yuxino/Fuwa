import CoreGraphics
import Foundation
import FuwaCore

func runPendingPinRequestsTests(runner: inout LogicTestRunner) {
    var requests = PendingPinRequests()
    guard case .reserved(let oldToken) = requests.reserve(
        windowID: 1, activeWindowIDs: [], maximumCount: 8
    ) else {
        runner.expect(false, "an empty coordinator admits the first pin")
        return
    }

    requests.clear()
    guard case .reserved(let newToken) = requests.reserve(
        windowID: 1, activeWindowIDs: [], maximumCount: 8
    ) else {
        runner.expect(false, "clear-all allows the same window to be pinned again")
        return
    }
    requests.finish(windowID: 1, token: oldToken)
    runner.expect(requests.contains(windowID: 1) && !requests.contains(windowID: 2),
                  "a replacement must skip only the exact window currently being pinned")
    runner.expect(
        requests.reserve(windowID: 1, activeWindowIDs: [], maximumCount: 8) == .duplicate,
        "an old async completion cannot remove the replacement pin reservation"
    )
    requests.finish(windowID: 1, token: newToken)
    runner.expect(!requests.contains(windowID: 1), "a completed request no longer blocks source selection")
    guard case .reserved = requests.reserve(
        windowID: 1, activeWindowIDs: [], maximumCount: 8
    ) else {
        runner.expect(false, "the owning request releases its reservation")
        return
    }

    requests.clear()
    var activeWindowIDs = Set<UInt32>()
    for windowID in UInt32(1)...8 {
        guard case .reserved = requests.reserve(
            windowID: windowID,
            activeWindowIDs: activeWindowIDs,
            maximumCount: 8
        ) else {
            runner.expect(false, "starting requests do not count twice toward the eight-pin limit")
            return
        }
        // startCapture is still suspended, but the session is already published.
        activeWindowIDs.insert(windowID)
    }
    runner.expect(
        requests.reserve(windowID: 9, activeWindowIDs: activeWindowIDs, maximumCount: 8)
            == .limitReached,
        "eight distinct starting pins fill the limit exactly"
    )
    runner.expect(
        requests.reserve(windowID: 8, activeWindowIDs: [], maximumCount: 8) == .duplicate,
        "a duplicate request at capacity is ignored rather than reporting a false limit error"
    )

    requests.clear()
    for windowID in UInt32(1)...8 {
        _ = requests.reserve(windowID: windowID, activeWindowIDs: [], maximumCount: 8)
    }
    runner.expect(
        requests.reserve(windowID: 9, activeWindowIDs: [], maximumCount: 8) == .limitReached,
        "unresolved requests reserve capacity before any session is created"
    )
    requests.clear()
    runner.expect(
        requests.reserve(windowID: 9, activeWindowIDs: activeWindowIDs, maximumCount: 8)
            == .limitReached,
        "completed active sessions still count after their request reservations are gone"
    )
    runner.expect(
        requests.reserve(windowID: 9, activeWindowIDs: [], maximumCount: 0) == .limitReached,
        "zero capacity admits no request"
    )

    // Region pins share the same eight-slot limit as window pins.
    requests.clear()
    var activeRegionIDs = Set<UUID>()
    for _ in 0..<8 {
        guard let token = requests.reserveRegion(
            activeWindowIDs: [],
            activeRegionCount: activeRegionIDs.count,
            maximumCount: 8
        ) else {
            runner.expect(false, "an empty region slot is admitted")
            return
        }
        // The coordinator registers the session and releases its pending
        // reservation in the same turn.
        activeRegionIDs.insert(token)
        requests.finish(regionToken: token)
    }
    runner.expect(
        requests.reserve(windowID: 1, activeWindowIDs: [], activeRegionCount: activeRegionIDs.count,
                         maximumCount: 8) == .limitReached,
        "eight active region pins fill the shared limit for window pins"
    )
    runner.expect(
        requests.reserveRegion(activeWindowIDs: [], activeRegionCount: activeRegionIDs.count,
                               maximumCount: 8) == nil,
        "eight active region pins fill the shared limit for region pins"
    )

    requests.clear()
    var pendingRegionIDs = Set<UUID>()
    for _ in 0..<8 {
        guard let token = requests.reserveRegion(
            activeWindowIDs: [], activeRegionCount: 0, maximumCount: 8
        ) else {
            runner.expect(false, "unresolved region requests reserve capacity before a session exists")
            return
        }
        pendingRegionIDs.insert(token)
    }
    runner.expect(
        requests.reserve(windowID: 1, activeWindowIDs: [], activeRegionCount: 0, maximumCount: 8)
            == .limitReached,
        "pending region reservations fill the shared limit for window pins"
    )
    runner.expect(
        requests.reserveRegion(activeWindowIDs: [], activeRegionCount: 0, maximumCount: 8) == nil,
        "pending region reservations fill the shared limit for region pins"
    )
    for token in pendingRegionIDs { requests.finish(regionToken: token) }
    guard case .reserved = requests.reserve(
        windowID: 1, activeWindowIDs: [], activeRegionCount: 0, maximumCount: 8
    ) else {
        runner.expect(false, "finishing a region reservation frees its slot")
        return
    }

    requests.clear()
    var mixedActiveWindows = Set<CGWindowID>()
    for windowID in UInt32(1)...3 {
        guard case .reserved(let token) = requests.reserve(
            windowID: windowID, activeWindowIDs: mixedActiveWindows,
            activeRegionCount: 3, maximumCount: 8
        ) else {
            runner.expect(false, "three window and three region pins leave room for two more")
            return
        }
        mixedActiveWindows.insert(windowID)
        requests.finish(windowID: windowID, token: token)
    }
    guard let fourthRegion = requests.reserveRegion(
        activeWindowIDs: mixedActiveWindows, activeRegionCount: 3, maximumCount: 8
    ) else {
        runner.expect(false, "three active window pins and three active region pins leave room for a region")
        return
    }
    guard case .reserved(let fourthWindowToken) = requests.reserve(
        windowID: 4, activeWindowIDs: mixedActiveWindows,
        activeRegionCount: 3, maximumCount: 8
    ) else {
        runner.expect(false, "three active window pins, three active region pins and one pending region leave room for a window")
        return
    }
    // The fourth region session registers, while the fourth window request is
    // still resolving.
    requests.finish(regionToken: fourthRegion)
    runner.expect(
        requests.reserve(windowID: 5, activeWindowIDs: mixedActiveWindows,
                         activeRegionCount: 4, maximumCount: 8) == .limitReached,
        "four active window pins, four active region pins, and a pending window pin fill the limit"
    )
    requests.finish(windowID: 4, token: fourthWindowToken)
}
