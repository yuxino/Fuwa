import CoreGraphics
import FuwaCore
import ScreenCaptureKit

/// What a pin captures: one source window, or a fixed rectangle of one display.
enum CaptureTarget {
    case window(ResolvedTarget)
    case region(RegionTarget)
}

/// A confirmed on-screen drag selection, in AppKit global coordinates.
struct RegionSelection: Sendable {
    let displayID: CGDirectDisplayID
    let appKitRect: CGRect
    let displayAppKitBounds: CGRect
}

/// A resolved display-region capture. `region.rect` is display-local points with
/// a top-left origin (SCStreamConfiguration.sourceRect space); `appKitFrame` is
/// the same rectangle in AppKit global coordinates for panel placement.
struct RegionTarget {
    let display: SCDisplay
    let region: DisplayCaptureRegion
    let descriptor: WindowDescriptor
    let coordinateSpace: DisplayCoordinateSpace
    let appKitFrame: CGRect
    let excludedWindows: [SCWindow]
    let displayNumber: Int
}