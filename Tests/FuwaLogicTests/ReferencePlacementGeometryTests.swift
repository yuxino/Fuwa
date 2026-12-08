import CoreGraphics
import FuwaCore

func runReferencePlacementGeometryTests(runner: inout LogicTestRunner) {
    let visible = CGRect(x: 0, y: 0, width: 1_920, height: 1_080)
    let frame = CGRect(x: 100, y: 600, width: 400, height: 300)

    runner.expect(
        ReferencePlacementGeometry.staggeredFrame(frame, existingFrames: [], visibleFrame: visible) == frame,
        "a first reference keeps its requested position"
    )

    runner.expect(
        ReferencePlacementGeometry.staggeredFrame(frame, existingFrames: [frame], visibleFrame: visible)
            == CGRect(x: 124, y: 576, width: 400, height: 300),
        "an overlapping reference cascades 24 points down-right"
    )

    runner.expect(
        ReferencePlacementGeometry.staggeredFrame(
            frame,
            existingFrames: [frame, CGRect(x: 124, y: 576, width: 400, height: 300)],
            visibleFrame: visible
        ) == CGRect(x: 148, y: 552, width: 400, height: 300),
        "each overlapping reference adds one more 24-point step"
    )

    let touching = CGRect(x: 500, y: 600, width: 200, height: 300)
    runner.expect(
        ReferencePlacementGeometry.staggeredFrame(frame, existingFrames: [touching], visibleFrame: visible) == frame,
        "edge-touching references do not count as overlapping"
    )

    let corner = CGRect(x: 1_520, y: 0, width: 400, height: 300)
    let staggeredCorner = ReferencePlacementGeometry.staggeredFrame(
        corner, existingFrames: [corner], visibleFrame: visible)
    runner.expect(
        staggeredCorner == CGRect(x: 1_496, y: 0, width: 400, height: 300),
        "a corner cascade steps the other way instead of clamping onto the existing pin"
    )
    runner.expect(
        staggeredCorner.maxX <= visible.maxX && staggeredCorner.minY >= visible.minY,
        "the alternate corner cascade stays inside the visible frame"
    )

    let oversized = CGRect(x: -100, y: 900, width: 400, height: 300)
    runner.expect(
        ReferencePlacementGeometry.staggeredFrame(oversized, existingFrames: [], visibleFrame: visible)
            == CGRect(x: 0, y: 780, width: 400, height: 300),
        "an off-screen request is clamped into the visible frame first"
    )

    runner.expect(
        ReferencePlacementGeometry.staggeredFrame(
            CGRect(x: 0, y: 0, width: 0, height: 300), existingFrames: [frame], visibleFrame: visible
        ) == CGRect(x: 0, y: 0, width: 0, height: 300),
        "degenerate frames pass through untouched"
    )

    // A pin larger than the visible frame must terminate instead of looping.
    let huge = CGRect(x: 0, y: 0, width: 2_400, height: 1_400)
    let hugeResult = ReferencePlacementGeometry.staggeredFrame(huge, existingFrames: [huge], visibleFrame: visible)
    runner.expect(hugeResult.size == huge.size, "clamping never resizes the candidate frame")
}