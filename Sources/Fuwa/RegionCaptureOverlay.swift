import AppKit
import FuwaCore

/// Drives the fullscreen region-selection overlay on every display. Release of
/// the mouse keeps the marquee visible; Return confirms, Escape (or a click
/// without a drag) cancels, exactly like the system screenshot selection.
@MainActor
final class RegionCaptureOverlayController {
    private(set) var isActive = false
    private var panels: [RegionCaptureOverlayPanel] = []
    private var latestSelection: RegionSelection?
    private var onConfirm: ((RegionSelection) -> Void)?
    private var onCancel: (() -> Void)?

    func begin(
        copy: FuwaCopy,
        onConfirm: @escaping (RegionSelection) -> Void,
        onCancel: @escaping () -> Void
    ) {
        guard !isActive, !NSScreen.screens.isEmpty else { return }
        isActive = true
        self.onConfirm = onConfirm
        self.onCancel = onCancel
        latestSelection = nil
        for screen in NSScreen.screens {
            let panel = RegionCaptureOverlayPanel(
                screen: screen,
                controller: self,
                instructions: copy.text(.regionOverlayInstructions)
            )
            panels.append(panel)
            panel.orderFrontRegardless()
        }
        panels.first?.makeKey()
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(screenParametersChanged),
            name: NSApplication.didChangeScreenParametersNotification,
            object: nil
        )
    }

    func dismiss() {
        guard isActive else { return }
        isActive = false
        NotificationCenter.default.removeObserver(self)
        for panel in panels {
            panel.overlayView.controller = nil
            panel.orderOut(nil)
        }
        panels.removeAll()
        latestSelection = nil
        onConfirm = nil
        onCancel = nil
    }

    func selectionChanged(_ selection: RegionSelection?, source: RegionCaptureOverlayView) {
        latestSelection = selection
        if selection != nil {
            for panel in panels where panel.overlayView !== source {
                panel.overlayView.clearSelection()
            }
        }
    }

    func confirmSelection() {
        guard let selection = latestSelection else { cancelSelection(); return }
        let handler = onConfirm
        dismiss()
        handler?(selection)
    }

    func cancelSelection() {
        let handler = onCancel
        dismiss()
        handler?()
    }

    @objc private func screenParametersChanged() {
        cancelSelection()
    }
}

/// Borderless, non-activating panel above normal windows but below the
/// screen-saver level. It can become key to receive Return/Escape without
/// activating Fuwa or permanently stealing focus from the frontmost app.
@MainActor
final class RegionCaptureOverlayPanel: NSPanel {
    let overlayView: RegionCaptureOverlayView

    init(screen: NSScreen, controller: RegionCaptureOverlayController, instructions: String) {
        overlayView = RegionCaptureOverlayView(frame: CGRect(origin: .zero, size: screen.frame.size))
        // The `screen:` convenience initializer re-enters the inherited
        // MainActor-isolated designated init from ObjC and traps under Swift 6
        // dynamic isolation checks; contentRect is already in global coordinates.
        super.init(
            contentRect: screen.frame,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        overlayView.controller = controller
        overlayView.screenFrame = screen.frame
        overlayView.displayID = (screen.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? NSNumber)
            .map { CGDirectDisplayID(truncating: $0) } ?? CGMainDisplayID()
        overlayView.instructions = instructions
        contentView = overlayView
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        isFloatingPanel = true
        hidesOnDeactivate = false
        sharingType = .none
        level = NSWindow.Level(rawValue: Int(CGWindowLevelForKey(.screenSaverWindow)) - 1)
        collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        isMovable = false
        animationBehavior = .none
    }

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func cancelOperation(_ sender: Any?) {
        overlayView.controller?.cancelSelection()
    }
}

@MainActor
final class RegionCaptureOverlayView: NSView {
    weak var controller: RegionCaptureOverlayController?
    var screenFrame: CGRect = .zero
    var displayID: CGDirectDisplayID = 0
    var instructions: String = ""

    private var dragOrigin: CGPoint?
    private var localSelection: CGRect?
    private var isDragging = false

    private static let brand = NSColor(red: 0.58, green: 0.44, blue: 0.86, alpha: 1)

    override var acceptsFirstResponder: Bool { true }
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override var isFlipped: Bool { false }

    override func resetCursorRects() {
        discardCursorRects()
        addCursorRect(bounds, cursor: .crosshair)
    }

    func clearSelection() {
        dragOrigin = nil
        localSelection = nil
        isDragging = false
        needsDisplay = true
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeKey()
        controller?.selectionChanged(nil, source: self)
        dragOrigin = convert(event.locationInWindow, from: nil)
        localSelection = nil
        isDragging = true
        needsDisplay = true
    }

    override func mouseDragged(with event: NSEvent) {
        guard let origin = dragOrigin else { return }
        let point = convert(event.locationInWindow, from: nil)
        let rect = CGRect(
            x: min(origin.x, point.x),
            y: min(origin.y, point.y),
            width: abs(point.x - origin.x),
            height: abs(point.y - origin.y)
        ).intersection(bounds)
        localSelection = rect.isNull ? nil : rect
        publishSelection()
        needsDisplay = true
    }

    override func mouseUp(with event: NSEvent) {
        isDragging = false
        dragOrigin = nil
        guard let rect = localSelection,
              rect.width >= RegionCaptureGeometry.minimumSide,
              rect.height >= RegionCaptureGeometry.minimumSide else {
            controller?.cancelSelection()
            return
        }
        publishSelection()
        needsDisplay = true
    }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 36, 76: controller?.confirmSelection()
        case 53: controller?.cancelSelection()
        default: break
        }
    }

    private func publishSelection() {
        guard let rect = localSelection else { return }
        controller?.selectionChanged(
            RegionSelection(
                displayID: displayID,
                appKitRect: rect.offsetBy(dx: screenFrame.minX, dy: screenFrame.minY),
                displayAppKitBounds: screenFrame
            ),
            source: self
        )
    }

    override func draw(_ dirtyRect: CGRect) {
        NSColor.black.withAlphaComponent(0.12).setFill()
        bounds.fill()
        drawInstructions()
        guard let rect = localSelection else { return }
        Self.brand.withAlphaComponent(0.16).setFill()
        rect.fill()
        Self.brand.setStroke()
        let border = NSBezierPath(rect: rect.insetBy(dx: 0.5, dy: 0.5))
        border.lineWidth = 1
        border.stroke()
        drawSizeLabel(for: rect)
    }

    private func drawInstructions() {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.systemFont(ofSize: 13, weight: .medium),
            .foregroundColor: NSColor.white
        ]
        let text = instructions as NSString
        let size = text.size(withAttributes: attributes)
        let pill = CGRect(
            x: bounds.midX - size.width / 2 - 14,
            y: bounds.maxY - size.height - 46,
            width: size.width + 28,
            height: size.height + 14
        )
        NSColor.black.withAlphaComponent(0.55).setFill()
        NSBezierPath(roundedRect: pill, xRadius: pill.height / 2, yRadius: pill.height / 2).fill()
        text.draw(
            at: CGPoint(x: pill.minX + 14, y: pill.minY + 7),
            withAttributes: attributes
        )
    }

    private func drawSizeLabel(for rect: CGRect) {
        let label = "\(Int(rect.width.rounded())) × \(Int(rect.height.rounded()))" as NSString
        let attributes: [NSAttributedString.Key: Any] = [
            .font: NSFont.monospacedDigitSystemFont(ofSize: 11, weight: .medium),
            .foregroundColor: NSColor.white
        ]
        let size = label.size(withAttributes: attributes)
        let pillSize = CGSize(width: size.width + 14, height: size.height + 8)
        var origin = CGPoint(x: rect.maxX - pillSize.width, y: rect.minY - pillSize.height - 6)
        if origin.y < bounds.minY + 4 { origin.y = min(rect.maxY + 6, bounds.maxY - pillSize.height - 4) }
        origin.x = min(max(origin.x, bounds.minX + 4), bounds.maxX - pillSize.width - 4)
        origin.y = min(max(origin.y, bounds.minY + 4), bounds.maxY - pillSize.height - 4)
        let pill = CGRect(origin: origin, size: pillSize)
        NSColor.black.withAlphaComponent(0.6).setFill()
        NSBezierPath(roundedRect: pill, xRadius: 5, yRadius: 5).fill()
        label.draw(at: CGPoint(x: pill.minX + 7, y: pill.minY + 4), withAttributes: attributes)
    }
}