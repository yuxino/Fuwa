import CoreGraphics
import FuwaCore

func runRegionCaptureGeometryTests(runner: inout LogicTestRunner) {
    let primary = CGRect(x: 0, y: 0, width: 1_920, height: 1_080)

    runner.expect(
        RegionCaptureGeometry.sourceRect(
            selection: CGRect(x: 100, y: 200, width: 400, height: 300),
            displayAppKitBounds: primary
        ) == CGRect(x: 100, y: 580, width: 400, height: 300),
        "an AppKit selection flips to display-local top-left points on the primary display"
    )

    let leftDisplay = CGRect(x: -1_280, y: -24, width: 1_280, height: 1_024)
    runner.expect(
        RegionCaptureGeometry.sourceRect(
            selection: CGRect(x: -1_180, y: 176, width: 320, height: 240),
            displayAppKitBounds: leftDisplay
        ) == CGRect(x: 100, y: 584, width: 320, height: 240),
        "a selection on a display with a negative origin stays display-local"
    )

    let aboveDisplay = CGRect(x: 100, y: 1_080, width: 1_440, height: 900)
    runner.expect(
        RegionCaptureGeometry.sourceRect(
            selection: CGRect(x: 300, y: 1_280, width: 200, height: 150),
            displayAppKitBounds: aboveDisplay
        ) == CGRect(x: 200, y: 550, width: 200, height: 150),
        "a selection on a display above the primary subtracts that display's origin"
    )

    runner.expect(
        RegionCaptureGeometry.sourceRect(
            selection: CGRect(x: 1_800, y: 900, width: 400, height: 400),
            displayAppKitBounds: primary
        ) == CGRect(x: 1_800, y: 0, width: 120, height: 180),
        "dragging past the display edge clamps the region to that display"
    )

    runner.expect(
        RegionCaptureGeometry.sourceRect(
            selection: CGRect(x: 500, y: 500, width: -200, height: -100),
            displayAppKitBounds: primary
        ) == CGRect(x: 300, y: 580, width: 200, height: 100),
        "a backwards drag standardizes into the same capturable rectangle"
    )

    for tooSmall in [
        CGRect(x: 10, y: 10, width: 4, height: 100),
        CGRect(x: 10, y: 10, width: 100, height: 4),
        CGRect(x: 10, y: 10, width: 0, height: 0)
    ] {
        runner.expect(
            RegionCaptureGeometry.sourceRect(selection: tooSmall, displayAppKitBounds: primary) == nil,
            "selections smaller than the minimum side are rejected"
        )
    }
    runner.expect(
        RegionCaptureGeometry.sourceRect(
            selection: CGRect(x: 3_000, y: 3_000, width: 100, height: 100),
            displayAppKitBounds: primary
        ) == nil,
        "a selection entirely outside the display is rejected"
    )
    runner.expect(
        RegionCaptureGeometry.sourceRect(
            selection: CGRect(x: CGFloat.infinity, y: 0, width: 100, height: 100),
            displayAppKitBounds: primary
        ) == nil,
        "non-finite selections are rejected"
    )
    runner.expect(
        RegionCaptureGeometry.sourceRect(selection: .null, displayAppKitBounds: primary) == nil,
        "null selections are rejected"
    )

    let region = DisplayCaptureRegion(displayID: 2, rect: CGRect(x: 100, y: 584, width: 320, height: 240))
    runner.expect(
        RegionCaptureGeometry.quartzBounds(
            region: region,
            displayQuartzBounds: CGRect(x: -1_280, y: 0, width: 1_280, height: 1_024)
        ) == CGRect(x: -1_180, y: 584, width: 320, height: 240),
        "region tracking bounds add the display's Quartz origin"
    )

    // Retina pixels come from the point scale, never from sourceRect itself.
    let retina = LiveCaptureSizing.fittedDimensions(pointWidth: 320, pointHeight: 240, pointScale: 2)
    runner.expect(retina == PixelDimensions(width: 640, height: 480),
                  "a Retina region captures double pixels while sourceRect stays in points")
    let scaled = LiveCaptureSizing.fittedDimensions(
        pointWidth: 320, pointHeight: 240, pointScale: 2, quality: CaptureQuality(percentage: 50)!)
    runner.expect(scaled == PixelDimensions(width: 320, height: 240),
                  "region quality percentages apply to the region's own pixel dimensions")
    let nonRetina = LiveCaptureSizing.fittedDimensions(pointWidth: 320, pointHeight: 240, pointScale: 1)
    runner.expect(nonRetina == PixelDimensions(width: 320, height: 240),
                  "a non-Retina region captures one pixel per point")

    let retinaBitmap = CGSize(width: 2_560, height: 1_440)
    let pointSource = CGSize(width: 1_280, height: 720)
    runner.expect(
        CaptureReferenceGeometry.referencePointSize(bitmapPixelSize: retinaBitmap, sourcePointSize: pointSource) == pointSource,
        "a paused Retina bitmap keeps the source point size as 100% scale"
    )
    let halfQuality = CGSize(width: 1_280, height: 720)
    runner.expect(
        CaptureReferenceGeometry.referencePointSize(bitmapPixelSize: halfQuality, sourcePointSize: pointSource) == pointSource,
        "a lower-quality bitmap with the same aspect still uses the point size"
    )
    let drifted = CaptureReferenceGeometry.referencePointSize(
        bitmapPixelSize: CGSize(width: 1_000, height: 400),
        sourcePointSize: CGSize(width: 200, height: 200)
    )
    runner.expect(
        drifted == CGSize(width: 200, height: 80),
        "a bitmap whose aspect drifted keeps that aspect at the source point width"
    )
    runner.expect(
        CaptureReferenceGeometry.referencePointSize(bitmapPixelSize: nil, sourcePointSize: pointSource) == pointSource,
        "a missing frozen bitmap leaves the source point size unchanged"
    )
    runner.expect(
        CaptureReferenceGeometry.referencePointSize(bitmapPixelSize: retinaBitmap, sourcePointSize: .zero) == retinaBitmap,
        "an unusable source size falls back to the bitmap dimensions"
    )
}