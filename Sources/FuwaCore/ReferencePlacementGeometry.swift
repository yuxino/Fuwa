import CoreGraphics

public enum ReferencePlacementGeometry {
    /// Keep a new reference/region pin from stacking invisibly on an existing one.
    /// Each existing reference overlapping the requested position pushes the new
    /// pin one `step` down-right, clamped to the display's visible frame. The
    /// offset stays bounded so a region pin lands near the rectangle the user
    /// actually selected instead of cascading across the whole screen.
    public static func staggeredFrame(
        _ frame: CGRect,
        existingFrames: [CGRect],
        visibleFrame: CGRect,
        step: CGFloat = 24
    ) -> CGRect {
        guard frame.width > 0, frame.height > 0,
              step.isFinite, step > 0,
              visibleFrame.width > 0, visibleFrame.height > 0 else { return frame }

        let candidate = clamped(frame, to: visibleFrame)
        let overlapCount = existingFrames.count(where: { overlaps($0, candidate) })
        guard overlapCount > 0 else { return candidate }
        let distance = step * CGFloat(min(overlapCount, 16))
        let moved = CGRect(
            x: candidate.minX + distance,
            y: candidate.minY - distance,
            width: candidate.width,
            height: candidate.height
        )
        return clamped(moved, to: visibleFrame)
    }

    private static func overlaps(_ lhs: CGRect, _ rhs: CGRect) -> Bool {
        let intersection = lhs.intersection(rhs)
        return !intersection.isNull && intersection.width > 0 && intersection.height > 0
    }

    private static func clamped(_ frame: CGRect, to visibleFrame: CGRect) -> CGRect {
        let maxX = max(visibleFrame.minX, visibleFrame.maxX - frame.width)
        let maxY = max(visibleFrame.minY, visibleFrame.maxY - frame.height)
        return CGRect(
            x: min(max(frame.minX, visibleFrame.minX), maxX),
            y: min(max(frame.minY, visibleFrame.minY), maxY),
            width: frame.width,
            height: frame.height
        )
    }
}