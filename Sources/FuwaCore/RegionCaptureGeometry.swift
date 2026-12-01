import CoreGraphics

/// A live capture region on one display, in display-local points with a top-left
/// origin — exactly the space `SCStreamConfiguration.sourceRect` expects for
/// display capture, independent of where the display sits in the global desktop.
public struct DisplayCaptureRegion: Equatable, Sendable {
    public let displayID: CGDirectDisplayID
    public let rect: CGRect

    public init(displayID: CGDirectDisplayID, rect: CGRect) {
        self.displayID = displayID
        self.rect = rect
    }
}

public enum RegionCaptureGeometry {
    public static let minimumSide: CGFloat = 8

    /// Convert an AppKit-global drag selection into display-local top-left points.
    /// The selection is clamped to the display it started on, so dragging past a
    /// screen edge still yields a capturable rect. `nil` means the selection is
    /// unusable (empty, non-finite, or smaller than `minimumSide` on either axis).
    public static func sourceRect(selection: CGRect, displayAppKitBounds: CGRect) -> CGRect? {
        guard isUsable(selection), isUsable(displayAppKitBounds) else { return nil }
        let clipped = selection.standardized.intersection(displayAppKitBounds)
        guard !clipped.isNull,
              clipped.width >= minimumSide, clipped.height >= minimumSide else { return nil }
        return CGRect(
            x: clipped.minX - displayAppKitBounds.minX,
            y: displayAppKitBounds.maxY - clipped.maxY,
            width: clipped.width,
            height: clipped.height
        )
    }

    /// The region's global Quartz rect, used as the tracking bounds of a region pin.
    public static func quartzBounds(
        region: DisplayCaptureRegion,
        displayQuartzBounds: CGRect
    ) -> CGRect {
        CGRect(
            x: displayQuartzBounds.minX + region.rect.minX,
            y: displayQuartzBounds.minY + region.rect.minY,
            width: region.rect.width,
            height: region.rect.height
        )
    }

    private static func isUsable(_ rect: CGRect) -> Bool {
        !rect.isNull && !rect.isInfinite
            && rect.width.isFinite && rect.height.isFinite
            && rect.minX.isFinite && rect.minY.isFinite
    }
}