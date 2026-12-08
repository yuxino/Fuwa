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
        // Down-right keeps a new pin near the rectangle the user selected.
        // At a screen corner that move clamps back onto the existing pin, so
        // the two references stack with no visible offset. Try the other
        // diagonals before accepting an exact stack.
        let directions: [(CGFloat, CGFloat)] = [(1, -1), (-1, -1), (1, 1), (-1, 1)]
        func landing(_ direction: (CGFloat, CGFloat)) -> CGRect {
            clamped(
                CGRect(
                    x: candidate.minX + direction.0 * distance,
                    y: candidate.minY + direction.1 * distance,
                    width: candidate.width,
                    height: candidate.height
                ),
                to: visibleFrame
            )
        }
        let preferred = landing(directions[0])
        if !matchesExistingFrame(preferred, existingFrames) { return preferred }
        for direction in directions.dropFirst() {
            let moved = landing(direction)
            if !matchesExistingFrame(moved, existingFrames) { return moved }
        }
        return preferred
    }

    private static func matchesExistingFrame(_ frame: CGRect, _ existing: [CGRect]) -> Bool {
        existing.contains { other in
            abs(other.minX - frame.minX) < 0.5
                && abs(other.minY - frame.minY) < 0.5
                && abs(other.width - frame.width) < 0.5
                && abs(other.height - frame.height) < 0.5
        }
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